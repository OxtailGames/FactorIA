// M79-P0a: ray tracing settings in the engine (docs/RAY_TRACING.md): the project key render.rayTracing, the command render.ray_tracing and
// Engine::set_ray_tracing. No effect draws with rays yet, so the setting is read, written, refused and reported (`active` false, with the
// reason); the renderer's own rows are tested in engine/render/tests/raytracing_tests.cpp.
#include <doctest.h>

#include <filesystem>
#include <fstream>
#include <iterator>
#include <string>

#include "fa/core/fs.h"
#include "fa/core/image_exr.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/internal/engine_impl.h"
#include "fa/runtime/project.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

struct TempProject {
    stdfs::path dir;
    explicit TempProject(const std::string& name, const std::string& renderBlock = "") {
        dir = fs::make_temp_dir("fa_raytracing_test_" + name).value();
        stdfs::create_directories(dir / "scenes");
        std::ofstream(dir / "factoria.json", std::ios::binary)
            << R"({ "format": "factoria.project/1", "name": "Ray Tracing Test", "id": "com.example.raytracing",
  "mainScene": "scenes/main.scene.json", "display": { "width": 320, "height": 180, "scaleMode": "fit" })"
            << renderBlock << "\n}";
        std::ofstream(dir / "scenes" / "main.scene.json", std::ios::binary)
            << R"({ "format": "factoria.scene/1", "entities": [ { "id": "cam", "components": { "Camera": {} } } ] })";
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

bool contains(const std::string& s, const std::string& part) { return s.find(part) != std::string::npos; }

}  // namespace

TEST_CASE("project: render.rayTracing loads, round-trips, defaults to off and teaches with the pointer") {
    TempProject plain("plain");
    auto s = load_project(plain.path());
    REQUIRE(s.ok());
    CHECK(s->rayTracing == render::RayTracingSettings{});
    CHECK_FALSE(s->to_json().contains("render"));  // off writes nothing

    TempProject set(
        "set",
        R"(, "render": { "rayTracing": { "enabled": true, "shadows": "soft", "gi": "probes", "raysPerPixel": 99 } })");
    auto t = load_project(set.path());
    REQUIRE_MESSAGE(t.ok(), t.error().message);
    CHECK(t->rayTracing.enabled);
    CHECK(t->rayTracing.shadows == render::RtShadows::Soft);
    CHECK(t->rayTracing.gi == render::RtGi::Probes);
    CHECK(t->rayTracing.raysPerPixel == 16);  // clamped
    const Json j = t->to_json();
    REQUIRE(j.contains("render"));
    CHECK(j["render"]["rayTracing"]["shadows"] == "soft");
    CHECK(j["render"]["rayTracing"]["raysPerPixel"] == 16);

    TempProject bad("bad", R"(, "render": { "rayTracing": { "shadows": "sofft" } })");
    auto b = load_project(bad.path());
    REQUIRE_FALSE(b.ok());
    CHECK(contains(b.error().message, "/render/rayTracing/shadows"));
    CHECK(contains(b.error().hint, "soft"));  // did you mean

    TempProject badKey("badkey", R"(, "render": { "rayTracing": { "reflection": true } })");
    auto k = load_project(badKey.path());
    REQUIRE_FALSE(k.ok());
    CHECK(contains(k.error().message, "/render/rayTracing/reflection"));
    CHECK(contains(k.error().hint, "reflections"));

    TempProject badType("badtype", R"(, "render": { "rayTracing": { "enabled": "yes" } })");
    auto y = load_project(badType.path());
    REQUIRE_FALSE(y.ok());
    CHECK(contains(y.error().message, "/render/rayTracing/enabled"));
}

TEST_CASE("render.ray_tracing: reads, sets and refuses without changing anything (no effect traces yet: active is "
          "false and says why)") {
    TempProject p("command");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    auto& c = e.commands();
    CHECK(c.info("render.ray_tracing") != nullptr);

    auto r = c.call("render.ray_tracing", Json::object());
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["enabled"] == false);
    CHECK(r.result["shadows"] == "off");
    CHECK(r.result["gi"] == "off");
    CHECK(r.result["raysPerPixel"] == 1);
    CHECK(r.result["maxInstances"] == 65536);
    CHECK(r.result["lightRays"] == 1);
    // Whether this machine's GPU can trace rays (a Mac with Metal ray tracing says true, a runner without says false and why):
    // `active` is false while no effect is on, whatever the device.
    REQUIRE(r.result["supported"].is_boolean());
    CHECK(r.result["active"] == false);
    CHECK(r.result["changed"] == false);
    CHECK(r.result["reason"] == "");  // off: nothing to explain
    // M79-P2a-3: the traced point, spot and area lights; the cap is the engine's, nothing is traced while the effect is off.
    REQUIRE(r.result["localShadows"].is_object());
    CHECK(r.result["localShadows"]["cap"] == render::kRtLocalShadowMaxLights);
    CHECK(r.result["localShadows"]["candidates"] == 0);
    CHECK(r.result["localShadows"]["traced"] == 0);

    r = c.call("render.ray_tracing", Json::parse(R"({"enabled":true,"shadows":"hard","raysPerPixel":4})"));
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["enabled"] == true);
    CHECK(r.result["shadows"] == "hard");
    CHECK(r.result["raysPerPixel"] == 4);
    CHECK(r.result["changed"] == true);
    CHECK(r.result["active"] == r.result["supported"]);          // the shadows are on: traced where the device traces
    CHECK_FALSE(r.result["reason"].get<std::string>().empty());  // the device's reason, or what is traced
    // A device that cannot trace says why (its own reason, never an empty string).
    if (!r.result["supported"].get<bool>()) CHECK(r.result["reason"].get<std::string>().size() > 10);
    CHECK(r.result["localShadows"]["cap"] == 3);
    if (r.result["active"].get<bool>())
        CHECK(contains(r.result["reason"].get<std::string>(), "point, spot and area lights"));
    CHECK(e.ray_tracing().shadows == render::RtShadows::Hard);

    // The same value again changes nothing, and a key that is not given is kept; numbers are clamped.
    r = c.call("render.ray_tracing", Json::parse(R"({"shadows":"hard","maxInstances":99999999})"));
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["changed"] == true);  // maxInstances moved (clamped to 1048576)
    CHECK(r.result["maxInstances"] == 1048576);
    CHECK(r.result["raysPerPixel"] == 4);
    CHECK(r.result["glassLayers"] == 4);
    r = c.call("render.ray_tracing", Json::parse(R"({"shadows":"hard","glassLayers":99})"));
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["glassLayers"] == 16);
    CHECK(e.ray_tracing().glassLayers == 16);
    r = c.call("render.ray_tracing", Json::parse(R"({"shadows":"hard"})"));
    REQUIRE(r.ok);
    CHECK(r.result["changed"] == false);

    // Wrong calls teach and change nothing.
    r = c.call("render.ray_tracing", Json::parse(R"({"shadows":"sofft"})"));
    REQUIRE_FALSE(r.ok);
    CHECK(contains(r.error.dump(), "soft"));
    r = c.call("render.ray_tracing", Json::parse(R"({"raysPerPixel":1.5})"));
    REQUIRE_FALSE(r.ok);
    r = c.call("render.ray_tracing", Json::parse(R"({"enable":true})"));
    REQUIRE_FALSE(r.ok);
    r = c.call("render.ray_tracing", Json::object());
    REQUIRE(r.ok);
    CHECK(r.result["shadows"] == "hard");
    CHECK(r.result["raysPerPixel"] == 4);
    e.shutdown();
}

TEST_CASE("project: a render.rayTracing start value is the setting the engine starts with") {
    TempProject p("start", R"(, "render": { "rayTracing": { "enabled": true, "ao": true, "gi": "perPixel" } })");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    CHECK(e.ray_tracing().enabled);
    CHECK(e.ray_tracing().ao);
    CHECK(e.ray_tracing().gi == render::RtGi::PerPixel);
    auto r = e.commands().call("render.ray_tracing", Json::object());
    REQUIRE(r.ok);
    CHECK(r.result["gi"] == "perPixel");
    e.shutdown();
}

TEST_CASE(
    "render.ray_tracing: with only ao on, active follows the device and the reason names the occlusion of the main "
    "camera, not the shadows") {
    TempProject p("aoonly");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    auto& c = e.commands();
    auto r = c.call("render.ray_tracing", Json::parse(R"({"enabled":true,"ao":true})"));
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["shadows"] == "off");
    CHECK(r.result["ao"] == true);
    CHECK(r.result["active"] == r.result["supported"]);  // ao alone is an effect that draws with rays
    const std::string reason = r.result["reason"].get<std::string>();
    REQUIRE_FALSE(reason.empty());
    if (r.result["supported"].get<bool>()) {
        CHECK(contains(reason, "ambient occlusion"));
        CHECK(contains(reason, "main camera"));
        CHECK_FALSE(contains(reason, "shadow"));
        CHECK_FALSE(contains(reason, "every world camera"));
    }
    // Shadows too: both are named, each as the main camera's.
    r = c.call("render.ray_tracing", Json::parse(R"({"shadows":"hard"})"));
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    if (r.result["supported"].get<bool>()) {
        const std::string both = r.result["reason"].get<std::string>();
        CHECK(contains(both, "shadow"));
        CHECK(contains(both, "ambient occlusion"));
        CHECK_FALSE(contains(both, "every world camera"));
    }
    // ao off again with shadows on: the occlusion is no longer named.
    r = c.call("render.ray_tracing", Json::parse(R"({"ao":false})"));
    REQUIRE(r.ok);
    if (r.result["supported"].get<bool>()) CHECK_FALSE(contains(r.result["reason"].get<std::string>(), "occlusion"));
    e.shutdown();
}

TEST_CASE(
    "render.ray_tracing: giPixel is inactive and empty until gi is perPixel, then follows the device and says what is "
    "traced") {
    TempProject p("gipixel");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    auto& c = e.commands();
    auto r = c.call("render.ray_tracing", Json::object());
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    REQUIRE(r.result["giPixel"].is_object());
    CHECK(r.result["giPixel"]["active"] == false);
    CHECK(r.result["giPixel"]["reason"] == "");
    r = c.call("render.ray_tracing", Json::parse(R"({"enabled":true,"gi":"perPixel"})"));
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["gi"] == "perPixel");
    CHECK(r.result["active"] == r.result["supported"]);  // the per-pixel GI is an effect that draws with rays
    // No frame has been drawn in this engine: not active, and it says why instead of staying silent.
    CHECK(r.result["giPixel"]["wanted"] == true);
    CHECK(r.result["giPixel"]["active"] == false);
    CHECK_FALSE(r.result["giPixel"]["reason"].get<std::string>().empty());
    const std::string reason = r.result["reason"].get<std::string>();
    REQUIRE_FALSE(reason.empty());
    CHECK_FALSE(contains(reason, "not made yet"));
    if (r.result["supported"].get<bool>()) CHECK(contains(reason, "indirect diffuse"));
    // M79-P4b-2: with no Ray Reconstruction the engine's denoiser is the one that works; AO and shadows are not listed.
    REQUIRE(r.result["denoiser"].is_object());
    CHECK(r.result["denoiser"]["gi"] == (r.result["supported"].get<bool>() ? "engine" : "off"));
    CHECK(r.result["denoiser"]["reflections"] == "off");
    CHECK(r.result["denoiser"]["reason"] == "");
    // Another gi value: the per-pixel status is empty again.
    r = c.call("render.ray_tracing", Json::parse(R"({"gi":"off"})"));
    REQUIRE(r.ok);
    CHECK(r.result["giPixel"]["active"] == false);
    CHECK(r.result["giPixel"]["reason"] == "");
    CHECK(r.result["denoiser"]["gi"] == "off");
    e.shutdown();
}

// ---- M79-P5a: render.pathTracer, render.path_tracer and render.pathtrace (docs/RAY_TRACING.md, "The path tracer") ----------------------------------------------

TEST_CASE(
    "project: render.pathTracer loads, round-trips, defaults to off (writes nothing) and teaches with the pointer") {
    TempProject plain("pt_plain");
    auto s = load_project(plain.path());
    REQUIRE(s.ok());
    CHECK(s->pathTracer == render::PathTracerSettings{});
    CHECK_FALSE(s->to_json().contains("render"));

    TempProject set(
        "pt_set",
        R"(, "render": { "pathTracer": { "enabled": true, "maxBounces": 99, "samplesPerFrame": 8, "fireflyClamp": 12.5, "seed": 3 } })");
    auto t = load_project(set.path());
    REQUIRE_MESSAGE(t.ok(), t.error().message);
    CHECK(t->pathTracer.enabled);
    CHECK(t->pathTracer.maxBounces == render::kPtMaxMaxBounces);  // clamped
    CHECK(t->pathTracer.samplesPerFrame == 8);
    CHECK(t->pathTracer.fireflyClamp == doctest::Approx(12.5f));
    CHECK(t->pathTracer.seed == 3);
    const Json j = t->to_json();
    REQUIRE(j.contains("render"));
    CHECK(j["render"]["pathTracer"]["samplesPerFrame"] == 8);
    CHECK_FALSE(j["render"].contains("rayTracing"));  // the two settings are independent

    TempProject bad("pt_bad", R"(, "render": { "pathTracer": { "maxBounce": 3 } })");
    auto u = load_project(bad.path());
    REQUIRE_FALSE(u.ok());
    CHECK(contains(u.error().message, "/render/pathTracer"));
    CHECK(contains(u.error().hint, "maxBounces"));
}

TEST_CASE("render.path_tracer: reads, sets, clamps and refuses without changing anything; the project's start value is "
          "what it starts with") {
    TempProject p("pt_command", R"(, "render": { "pathTracer": { "maxBounces": 6 } })");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    auto& c = e.commands();
    CHECK(c.info("render.path_tracer") != nullptr);
    CHECK(c.info("render.pathtrace") != nullptr);
    auto r = c.call("render.path_tracer", Json::object());
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["enabled"] == false);
    CHECK(r.result["maxBounces"] == 6);
    CHECK(r.result["samplesPerFrame"] == 1);
    CHECK(r.result["active"] == false);
    CHECK(r.result["samples"] == 0);
    REQUIRE(r.result["supported"].is_boolean());
    CHECK(r.result["changed"] == false);

    r = c.call("render.path_tracer", Json::parse(R"({"enabled":true,"samplesPerFrame":500,"seed":9})"));
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["enabled"] == true);
    CHECK(r.result["samplesPerFrame"] == 64);  // clamped
    CHECK(r.result["maxBounces"] == 6);        // kept
    CHECK(r.result["changed"] == true);
    // On a device that cannot trace, the reason names the way out; on one that can, the picture is on.
    const std::string reason = r.result["reason"].get<std::string>();
    REQUIRE_FALSE(reason.empty());
    if (!r.result["supported"].get<bool>()) CHECK(contains(reason, "graphics.backend"));
    CHECK(e.path_tracer().enabled);
    // The ray tracing status reports it too.
    auto rt = c.call("render.ray_tracing", Json::object());
    REQUIRE(rt.ok);
    REQUIRE(rt.result.contains("pathTracer"));
    CHECK(rt.result["pathTracer"]["enabled"] == true);

    r = c.call("render.path_tracer", Json::parse(R"({"maxBounce":3})"));
    REQUIRE_FALSE(r.ok);
    CHECK(contains(r.error.dump(), "maxBounces"));
    r = c.call("render.path_tracer", Json::parse(R"({"enabled":"yes"})"));
    REQUIRE_FALSE(r.ok);
    r = c.call("render.path_tracer", Json::object());
    REQUIRE(r.ok);
    CHECK(r.result["samplesPerFrame"] == 64);
    CHECK(r.result["seed"] == 9);
    e.shutdown();
}

TEST_CASE("render.pathtrace: teaches where no device traces rays; where one does it writes a PNG, twice the same, and "
          "puts the settings back") {
    TempProject p("pt_render");
    // A floor and a sun, so the main camera has something to trace.
    std::ofstream(p.dir / "scenes" / "main.scene.json", std::ios::binary | std::ios::trunc)
        << R"({ "format": "factoria.scene/1", "entities": [
  { "id": "cam", "components": { "Transform": { "position": [0, 3, 8], "rotation": [-20, 0, 0] }, "Camera": {} } },
  { "id": "floor", "components": { "Transform": { "scale": [10, 1, 10] }, "MeshRenderer": { "mesh": "plane" } } },
  { "id": "box", "components": { "Transform": { "position": [0, 1, 0] }, "MeshRenderer": { "mesh": "cube" } } },
  { "id": "sun", "components": { "Transform": { "rotation": [-50, 30, 0] }, "Light": { "type": "Directional" } } } ] })";
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    auto& c = e.commands();
    const Json status = e.ray_tracing_status();
    const std::string file = (p.dir / "pt.png").generic_string();
    auto r = c.call("render.pathtrace", Json::parse(R"({"samples":8,"path":")" + file + R"("})"));
    if (!status.value("supported", false)) {
        REQUIRE_FALSE(r.ok);
        CHECK(contains(r.error.dump(), "graphics.backend"));
        CHECK_FALSE(e.path_tracer().enabled);
        MESSAGE("skipped the picture: this machine's device cannot trace rays ("
                << status.value("reason", std::string()) << ")");
        e.shutdown();
        return;
    }
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["samples"] == 8);
    CHECK(r.result["converged"] == true);
    CHECK_FALSE(r.result["device"].get<std::string>().empty());
    CHECK(r.result["width"].get<int>() > 0);
    CHECK(stdfs::exists(p.dir / "pt.png"));
    CHECK(stdfs::file_size(p.dir / "pt.png") > 100);
    CHECK_FALSE(e.path_tracer().enabled);  // put back
    auto first = [&] {
        std::ifstream in(p.dir / "pt.png", std::ios::binary);
        return std::string((std::istreambuf_iterator<char>(in)), std::istreambuf_iterator<char>());
    }();
    r = c.call("render.pathtrace", Json::parse(R"({"samples":8,"path":")" + file + R"("})"));
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    std::ifstream in(p.dir / "pt.png", std::ios::binary);
    CHECK(first == std::string((std::istreambuf_iterator<char>(in)), std::istreambuf_iterator<char>()));
    // The same render as OpenEXR: the light before tone mapping, which needs a linear colour space.
    const std::string exr = (p.dir / "pt.exr").generic_string();
    // In a gamma scene it is refused before a sample is drawn (a billion of them would never end).
    e.world().settings().colorSpace = ColorSpace::Gamma;
    const std::uint64_t drawn = e.renderer()->path_tracer_status().samples;
    r = c.call("render.pathtrace", Json::parse(R"({"samples":4096,"path":")" + exr + R"("})"));
    REQUIRE_FALSE(r.ok);
    CHECK(r.error.dump().find("gamma colour space") != std::string::npos);
    CHECK(e.renderer()->path_tracer_status().samples == drawn);
    e.world().settings().colorSpace = ColorSpace::Linear;
    e.step(1);
    r = c.call("render.pathtrace", Json::parse(R"({"samples":8,"path":")" + exr + R"("})"));
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["format"] == "exr");
    CHECK(r.result["samples"] == 8);
    auto light = load_exr(exr);
    REQUIRE_MESSAGE(light.ok(), light.error().message);
    CHECK(light->width == r.result["width"].get<int>());
    CHECK(light->height == r.result["height"].get<int>());
    double sum = 0;
    for (float v : light->data) sum += v;
    CHECK(sum > 0.0);
    CHECK_FALSE(e.path_tracer().enabled);
    // A wrong call teaches before it draws.
    r = c.call("render.pathtrace", Json::parse(R"({"samples":0})"));
    REQUIRE_FALSE(r.ok);
    CHECK(contains(r.error.dump(), "/samples"));
    e.shutdown();
}

TEST_CASE("render.ray_tracing: presetCap says what the graphics preset allows, in either order, and never turns ray "
          "tracing on") {
    TempProject p("presetcap");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    auto& c = e.commands();
    const auto read = [&] {
        auto r = c.call("render.ray_tracing", Json::object());
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        return r.result;
    };

    // No preset: nothing is capped, and the effective setting is the setting.
    Json r = read();
    REQUIRE(r["presetCap"].is_object());
    CHECK(r["presetCap"]["preset"] == "custom");
    CHECK(r["presetCap"]["capped"] == false);
    CHECK(r["presetCap"]["effective"]["shadows"] == "off");

    // A preset first, the setting after: high lowers soft to hard and takes reflections and translucency away; the setting itself is as written.
    REQUIRE(c.call("graphics.preset", Json::parse(R"({"name":"high"})")).ok);
    auto set = c.call("render.ray_tracing",
                      Json::parse(R"({"enabled":true,"shadows":"soft","ao":true,"reflections":true,"translucency":true,
                                      "gi":"probes","raysPerPixel":8})"));
    REQUIRE_MESSAGE(set.ok, set.error.dump());
    r = set.result;
    CHECK(r["shadows"] == "soft");
    CHECK(r["reflections"] == true);
    CHECK(r["presetCap"]["preset"] == "high");
    CHECK(r["presetCap"]["capped"] == true);
    CHECK(r["presetCap"]["effective"]["shadows"] == "hard");
    CHECK(r["presetCap"]["effective"]["ao"] == true);
    CHECK(r["presetCap"]["effective"]["reflections"] == false);
    CHECK(r["presetCap"]["effective"]["translucency"] == false);
    CHECK(r["presetCap"]["effective"]["gi"] == "off");
    CHECK(r["presetCap"]["effective"]["raysPerPixel"] == 2);
    // M79-P4a x P6a: the project asked for gi probes and high does not allow them: the probes are not wanted, not active, and the reason
    // says the preset (the setting itself still says "probes").
    CHECK(r["gi"] == "probes");
    REQUIRE(r["giProbes"].is_object());
    CHECK(r["giProbes"]["wanted"] == false);
    CHECK(r["giProbes"]["active"] == false);
    CHECK(contains(r["giProbes"]["reason"].get<std::string>(), "graphics preset \"high\""));
    CHECK(r["active"] == r["supported"]);  // hard shadows and ao are left: traced where the device traces
    if (r["supported"].get<bool>()) CHECK(contains(r["reason"].get<std::string>(), "graphics preset \"high\""));

    // M79-P4b-1 x P6a: the same for gi perPixel: high does not allow it, so the per-pixel GI is not wanted, not active, and says the preset.
    set = c.call("render.ray_tracing", Json::parse(R"({"gi":"perPixel"})"));
    REQUIRE_MESSAGE(set.ok, set.error.dump());
    r = set.result;
    CHECK(r["gi"] == "perPixel");
    CHECK(r["presetCap"]["capped"] == true);
    CHECK(r["presetCap"]["effective"]["gi"] == "off");
    REQUIRE(r["giPixel"].is_object());
    CHECK(r["giPixel"]["wanted"] == false);
    CHECK(r["giPixel"]["active"] == false);
    CHECK(contains(r["giPixel"]["reason"].get<std::string>(), "graphics preset \"high\""));
    CHECK(r["giProbes"]["wanted"] == false);
    REQUIRE(
        c.call("render.ray_tracing", Json::parse(R"({"gi":"probes"})")).ok);  // back to what the rest of the case reads

    // low and medium trace nothing: not active, whatever the device.
    for (const char* preset : {"low", "medium"}) {
        REQUIRE(c.call("graphics.preset", Json::parse(std::string(R"({"name":")") + preset + R"("})")).ok);
        r = read();
        CHECK(r["presetCap"]["capped"] == true);
        CHECK(r["presetCap"]["effective"]["shadows"] == "off");
        CHECK(r["presetCap"]["effective"]["ao"] == false);
        CHECK(r["active"] == false);
        CHECK(r["enabled"] == true);  // the project's own setting is untouched
    }

    // ultra and custom lift the cap, in the other order too (the setting first, the preset after).
    for (const char* preset : {"ultra", "custom"}) {
        REQUIRE(c.call("graphics.preset", Json::parse(std::string(R"({"name":")") + preset + R"("})")).ok);
        r = read();
        CHECK(r["presetCap"]["capped"] == false);
        CHECK(r["presetCap"]["effective"]["shadows"] == "soft");
        CHECK(r["presetCap"]["effective"]["reflections"] == true);
        CHECK(r["presetCap"]["effective"]["gi"] == "probes");
        CHECK(r["giProbes"]["wanted"] == true);
        CHECK(r["presetCap"]["effective"]["raysPerPixel"] == 8);
    }

    // A preset never turns ray tracing on: with the switch off, high has nothing to cap and nothing is active.
    REQUIRE(c.call("render.ray_tracing", Json::parse(R"({"enabled":false})")).ok);
    REQUIRE(c.call("graphics.preset", Json::parse(R"({"name":"high"})")).ok);
    r = read();
    CHECK(r["enabled"] == false);
    CHECK(r["active"] == false);
    CHECK(r["presetCap"]["effective"]["enabled"] == false);
    // A project that asks for less than the preset allows is not capped.
    REQUIRE(c.call("render.ray_tracing",
                   Json::parse(R"({"enabled":true,"shadows":"hard","ao":false,"reflections":false,"translucency":false,
                                                         "gi":"off","raysPerPixel":1})"))
                .ok);
    r = read();
    CHECK(r["presetCap"]["capped"] == false);
}
