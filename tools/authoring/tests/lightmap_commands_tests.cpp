// lightmap.bake, lightmap.bake_start / bake_status / bake_cancel (M73.4c): the jobs, the mapping of the scene to the bake, the files, the
// determinism across thread counts. The numbers of the bake itself are tested in engine/scene/tests/test_lightmap_bake.cpp; the render of a
// baked scene in engine/render/tests/lightmap_tests.cpp and tools/cli/tests/lightmap_bake_test.cpp.
#include <doctest.h>

#include <array>
#include <chrono>
#include <cmath>
#include <cstdlib>
#include <filesystem>
#include <format>
#include <fstream>
#include <functional>
#include <iterator>
#include <limits>
#include <map>
#include <set>
#include <thread>

#include "fa/core/command.h"
#include "fa/core/fs.h"
#include "fa/core/image_exr.h"
#include "fa/core/image_float.h"
#include "fa/render/hdri.h"
#include "fa/render/lightmap_geometry.h"
#include "fa/runtime/engine.h"
#include "fa/scene/components.h"
#include "fa/scene/lightmap_bake.h"
#include "fa/scene/light_probes.h"
#include "fa/scene/lightmap_manifest.h"
#include "fa/scene/lightmap_uv.h"
#include "lightmap_bake_job.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

const char* kProject = R"({
  "format": "factoria.project/1",
  "name": "Lightmap Commands Test",
  "id": "com.example.lightmapcommands",
  "mainScene": "scenes/main.scene.json",
  "display": { "width": 320, "height": 180, "scaleMode": "pixelPerfect" },
  "physics": { "fixedHz": 60, "pixelsPerMeter": 100 }
})";

// A floor, a box, a baked sun and an ambient sky: small enough to bake in a fraction of a second at 4 texels per meter.
std::string scene_text(const std::string& extra = "", const std::string& settings = R"("ambientLight": "#404060")") {
    return R"({
  "format": "factoria.scene/1",
  "settings": { )" +
           settings + R"( },
  "entities": [
    { "id": "cam", "name": "Camera", "components": { "Transform": { "position": [0, 2, 6] }, "Camera": { "clearColor": "#202020" } } },
    { "id": "floor", "name": "floor", "components": { "Transform": { "position": [0, -0.1, 0], "scale": [6, 0.2, 6] }, "MeshRenderer": { "mesh": "cube" } } },
    { "id": "box", "name": "box", "components": { "Transform": { "position": [0, 0.5, 0] }, "MeshRenderer": { "mesh": "cube", "color": "#c08040" } } },
    { "id": "sun", "name": "sun", "components": { "Transform": { "rotation": [-50, 30, 0] }, "Light": { "type": "directional", "intensity": 2, "mode": "baked" } } })" +
           extra + R"(
  ]
})";
}

struct TempProject {
    stdfs::path dir;
    explicit TempProject(const std::string& name, const std::string& scene = scene_text()) {
        dir = fs::make_temp_dir("fa_lightmapcmd_test_" + name).value();
        stdfs::create_directories(dir / "scenes");
        std::ofstream(dir / "factoria.json", std::ios::binary) << kProject;
        std::ofstream(dir / "scenes/main.scene.json", std::ios::binary) << scene;
        std::ofstream(dir / "scenes/other.scene.json", std::ios::binary) << scene_text();
    }
    ~TempProject() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    // The files of the scenes folder, sorted.
    std::vector<std::string> files() const {
        std::vector<std::string> out;
        for (const auto& f : stdfs::directory_iterator(dir / "scenes")) out.push_back(f.path().filename().string());
        std::sort(out.begin(), out.end());
        return out;
    }
    std::string read(const std::string& rel) const {
        std::ifstream in(dir / rel, std::ios::binary);
        return std::string((std::istreambuf_iterator<char>(in)), std::istreambuf_iterator<char>());
    }
};

EngineConfig cfg(const TempProject& p, const char* threads = "2") {
    EngineConfig c;
    c.projectDir = p.dir.generic_string();
    c.headless = true;
    c.hotReload = false;
    c.jobThreads = threads;
    return c;
}

// A cheap bake: 4 texels per meter, 8 samples, no denoiser.
Json small(Json more = Json::object()) {
    Json a = Json::object(
        {{"texelsPerMeter", 4}, {"samples", 8}, {"shadowSamples", 2}, {"denoiseRadius", 0}, {"maxPageSize", 256}});
    for (auto it = more.begin(); it != more.end(); ++it) a[it.key()] = it.value();
    return a;
}

// bake_status until the job leaves "running" (a deadline far above what the tiny bake needs).
Json wait_done(Engine& e, const std::string& job) {
    const auto deadline = std::chrono::steady_clock::now() + std::chrono::seconds(600);
    for (;;) {
        auto r = e.commands().call("lightmap.bake_status", Json::object({{"job", job}}));
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        if (r.result["state"] != "running") return r.result;
        REQUIRE(std::chrono::steady_clock::now() < deadline);
        std::this_thread::sleep_for(std::chrono::milliseconds(5));
    }
}

}  // namespace

TEST_CASE("lightmap.bake: bakes the scene, writes the pages and the manifest, and sets SceneSettings.lightmaps") {
    TempProject p("sync");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    auto r = e.commands().call("lightmap.bake", small());
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["manifest"] == "scenes/main.lightmap.json");
    CHECK(r.result["applied"] == true);
    CHECK(r.result["entities"] == 2);  // the floor and the box; the sun and the camera have no mesh
    CHECK(r.result["texels"].get<double>() > 100);
    CHECK(r.result["rays"].get<double>() > 1000);
    CHECK(e.world().settings().lightmaps == "scenes/main.lightmap.json");

    auto manifest = load_lightmap_manifest("scenes/main.lightmap.json");
    REQUIRE_MESSAGE(manifest.ok(), manifest.error().message);
    CHECK(manifest->version == kLightmapManifestVersion);
    CHECK(manifest->uvVersion == kLightmapUvVersion);
    REQUIRE(manifest->pages.size() >= 1);
    CHECK(manifest->pages.size() == r.result["pages"].size());
    CHECK(manifest->find(e.world().id_of(e.world().find("floor"))) != nullptr);
    for (const LightmapEntry& en : manifest->entities) {
        CHECK(en.mesh == "cube");
        CHECK(en.uv == "generated");
        CHECK(en.page >= 0);
        CHECK(en.page < int(manifest->pages.size()));
        CHECK(en.scaleOffset[0] > 0);
        CHECK(en.scaleOffset[0] + en.scaleOffset[2] <= 1.0001f);  // the square is inside the page
        CHECK(en.scaleOffset[1] + en.scaleOffset[3] <= 1.0001f);
    }
    // The pages hold light: the floor is lit by the baked sun (a page that is all black is a bake that lost its light).
    double sum = 0;
    for (const LightmapPage& pg : manifest->pages) {
        auto img = load_hdr(pg.file);
        REQUIRE_MESSAGE(img.ok(), img.error().message);
        CHECK(img->width == pg.width);
        CHECK(img->height == pg.height);
        for (float v : img->data) {
            CHECK(std::isfinite(v));
            sum += v;
        }
    }
    CHECK(sum > 10.0);
}

TEST_CASE("lightmap.bake: format exr writes the same light as .exr pages, and each bake replaces the other kind") {
    TempProject p("exr");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    auto& c = e.commands();
    REQUIRE(c.call("lightmap.bake", small()).ok);
    auto rgbe = load_lightmap_manifest("scenes/main.lightmap.json");
    REQUIRE(rgbe.ok());
    REQUIRE(rgbe->pages.size() >= 1);
    auto first = load_hdr(rgbe->pages[0].file);
    REQUIRE(first.ok());

    auto r = c.call("lightmap.bake", small(Json::object({{"format", "exr"}})));
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    auto manifest = load_lightmap_manifest("scenes/main.lightmap.json");
    REQUIRE_MESSAGE(manifest.ok(), manifest.error().message);
    for (const LightmapPage& pg : manifest->pages) CHECK(fs::extension(pg.file) == ".exr");
    for (const std::string& f : p.files()) CHECK(fs::extension(f) != ".hdr");
    auto second = load_exr(manifest->pages[0].file);
    REQUIRE_MESSAGE(second.ok(), second.error().message);
    REQUIRE(second->data.size() == first->data.size());
    int far = 0;  // RGBE keeps 1/256 of the brightest channel of a texel, a half float more
    for (std::size_t i = 0; i < first->data.size(); ++i)
        far += std::fabs(first->data[i] - second->data[i]) > 0.02f * std::max(1.0f, std::fabs(second->data[i]));
    CHECK(far == 0);

    REQUIRE(c.call("lightmap.bake", small()).ok);
    for (const std::string& f : p.files()) CHECK(fs::extension(f) != ".exr");
}

TEST_CASE("lightmap.bake: arguments are checked with a JSON pointer and a hint before anything is baked") {
    TempProject p("args");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    auto& c = e.commands();
    auto bad = [&](Json args, const std::string& needle) {
        auto r = c.call("lightmap.bake", std::move(args));
        CHECK_FALSE(r.ok);
        CHECK_MESSAGE(r.error.dump().find(needle) != std::string::npos, r.error.dump());
        CHECK(p.files().size() == 2);  // nothing was written
    };
    bad(Json::object({{"samples", 0}}), "/samples");
    bad(Json::object({{"samples", 2.5}}), "/samples");
    bad(Json::object({{"maxPageSize", 99999}}), "/maxPageSize");
    bad(Json::object({{"texelsPerMeter", -1}}), "/texelsPerMeter");
    bad(Json::object({{"texelsPerMeter", "lots"}}), "/texelsPerMeter");
    bad(Json::object({{"sky", "gradiant"}}), "gradient");
    bad(Json::object({{"path", "scenes/main.json"}}), ".lightmap.json");
    bad(Json::object({{"path", "../outside.lightmap.json"}}), "outside");
    bad(Json::object({{"apply", "yes"}}), "/apply");
    bad(Json::object({{"device", "gpuu"}}), "gpu");
    bad(Json::object({{"device", 3}}), "/device");
    bad(Json::object({{"sky", "environment"}}), "environmentMap");
    bad(Json::object({{"format", "png"}}), "/format");
    bad(Json::object({{"format", 2}}), "/format");
    // A scene with nothing that receives light.
    CHECK(c.call("scene.set_component", Json::object({{"id", "floor"},
                                                      {"component", "MeshRenderer"},
                                                      {"fields", Json::object({{"receiveGI", false}})}}))
              .ok);
    CHECK(c.call("scene.set_component",
                 Json::object(
                     {{"id", "box"}, {"component", "MeshRenderer"}, {"fields", Json::object({{"lightmapScale", 0}})}}))
              .ok);
    bad(Json::object(), "nothing to bake");
}

TEST_CASE("lightmap jobs: start, poll, finish, and the result is handed to the scene once") {
    TempProject p("job");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    auto& c = e.commands();
    auto started = c.call("lightmap.bake_start", small());
    REQUIRE_MESSAGE(started.ok, started.error.dump());
    const std::string job = started.result["job"];
    CHECK(job.rfind("bake:", 0) == 0);
    CHECK(started.result["manifest"] == "scenes/main.lightmap.json");
    const Json done = wait_done(e, job);
    CHECK_MESSAGE(done["state"] == "done", done.dump());
    CHECK(done["progress"] == 1);
    CHECK(done["result"]["entities"] == 2);
    CHECK(done["handOver"]["applied"] == true);
    CHECK(done["handOver"]["settingsChanged"] == true);
    CHECK(e.world().settings().lightmaps == "scenes/main.lightmap.json");
    // Asked again: the same answer, the hand-over is not repeated.
    auto again = c.call("lightmap.bake_status", Json::object({{"job", job}}));
    REQUIRE(again.ok);
    CHECK(again.result["state"] == "done");
    CHECK(again.result["handOver"] == done["handOver"]);
    // A finished job is not an error to cancel.
    auto late = c.call("lightmap.bake_cancel", Json::object({{"job", job}}));
    REQUIRE_MESSAGE(late.ok, late.error.dump());
    CHECK(late.result["state"] == "done");
    CHECK(late.result["note"].get<std::string>().find("already ended") != std::string::npos);
}

TEST_CASE(
    "lightmap jobs: an unknown job, a missing job and a second bake of the same manifest are refused with a hint") {
    TempProject p("unknown");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    auto& c = e.commands();
    for (const char* name : {"lightmap.bake_status", "lightmap.bake_cancel"}) {
        auto none = c.call(name, Json::object({{"job", "bake:99"}}));
        CHECK_FALSE(none.ok);
        CHECK(none.error.dump().find("unknown_job") != std::string::npos);
        CHECK(none.error.dump().find("no bake job exists") != std::string::npos);
        auto missing = c.call(name, Json::object());
        CHECK_FALSE(missing.ok);
        CHECK(missing.error.dump().find("job") != std::string::npos);
    }
    // A slow bake that is still running refuses a second one for the same manifest, and does not refuse another file.
    auto first =
        c.call("lightmap.bake_start", Json::object({{"texelsPerMeter", 64}, {"samples", 3000}, {"maxPageSize", 1024}}));
    REQUIRE_MESSAGE(first.ok, first.error.dump());
    const std::string job = first.result["job"];
    auto second = c.call("lightmap.bake_start", small());
    CHECK_FALSE(second.ok);
    CHECK(second.error.dump().find("already running") != std::string::npos);
    auto named = c.call("lightmap.bake_status", Json::object({{"job", "bake:98"}}));
    CHECK(named.error.dump().find(job) != std::string::npos);  // the hint lists the live jobs
    auto cancel = c.call("lightmap.bake_cancel", Json::object({{"job", job}}));
    REQUIRE_MESSAGE(cancel.ok, cancel.error.dump());
    const Json end = wait_done(e, job);
    CHECK(end["state"] == "cancelled");
}

TEST_CASE("lightmap jobs: cancel stops a running bake, writes nothing and a second cancel is not an error") {
    TempProject p("cancel");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    auto& c = e.commands();
    // About a thousand million rays: minutes. It is cancelled as soon as it traces.
    auto started =
        c.call("lightmap.bake_start", Json::object({{"texelsPerMeter", 64}, {"samples", 3000}, {"maxPageSize", 1024}}));
    REQUIRE_MESSAGE(started.ok, started.error.dump());
    const std::string job = started.result["job"];
    // The phases before "trace" (unwrap, pack, rasterize) take seconds in Debug but went past 120 s twice in a row in
    // CI's Coverage job (instrumented code, two tests at once on a loaded runner): the wait only guards a hang.
    const auto deadline = std::chrono::steady_clock::now() + std::chrono::seconds(600);
    for (;;) {
        auto s = c.call("lightmap.bake_status", Json::object({{"job", job}}));
        REQUIRE(s.ok);
        INFO("last status: " << s.result.dump());
        REQUIRE(s.result["state"] == "running");
        if (s.result["phase"] == "trace") {
            CHECK(s.result["progress"].get<double>() >= 0.1);
            CHECK(s.result["progress"].get<double>() < 1.0);
            break;
        }
        REQUIRE(std::chrono::steady_clock::now() < deadline);
        std::this_thread::sleep_for(std::chrono::milliseconds(2));
    }
    auto first = c.call("lightmap.bake_cancel", Json::object({{"job", job}}));
    REQUIRE_MESSAGE(first.ok, first.error.dump());
    auto second = c.call("lightmap.bake_cancel", Json::object({{"job", job}}));
    REQUIRE_MESSAGE(second.ok, second.error.dump());
    const Json end = wait_done(e, job);
    CHECK(end["state"] == "cancelled");
    CHECK(end["error"].get<std::string>().find("no file was changed") != std::string::npos);
    CHECK(p.files().size() == 2);  // main and other, nothing else: no page, no manifest
    CHECK(e.world().settings().lightmaps.empty());
    // The same bake can start again once the first one ended.
    auto again = c.call("lightmap.bake_start", small());
    REQUIRE_MESSAGE(again.ok, again.error.dump());
    CHECK(wait_done(e, again.result["job"])["state"] == "done");
}

TEST_CASE("lightmap.bake: a cancel in any phase ends the bake with the code cancelled and leaves no file") {
    for (const char* phase : {"starting", "geometry", "layout", "prepare", "rasterize", "trace", "denoise", "dilate"}) {
        CAPTURE(phase);
        TempProject p(std::string("phase_") + phase);
        Engine e;
        std::string err;
        REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
        std::atomic<bool> flag{false};
        bool seen = false;
        CommandCancelScope cancelScope(&flag);
        CommandProgressScope progressScope([&](std::string_view message) {
            if (message.find(std::string(": ") + phase) != std::string_view::npos) {
                seen = true;
                flag.store(true);
            }
            return true;
        });
        Json args = small();
        args["denoiseRadius"] = 1;  // the denoise phase exists
        auto r = e.commands().call("lightmap.bake", args);
        CHECK(seen);
        CHECK_FALSE(r.ok);
        CHECK_MESSAGE(r.error.dump().find("cancelled") != std::string::npos, r.error.dump());
        CHECK(p.files().size() == 2);
        CHECK(e.world().settings().lightmaps.empty());
    }
}

TEST_CASE("lightmap jobs: a result is not given to a scene it was not made for") {
    TempProject p("scene");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    auto& c = e.commands();
    auto started = c.call("lightmap.bake_start", small());
    REQUIRE_MESSAGE(started.ok, started.error.dump());
    REQUIRE_MESSAGE(e.load_scene("scenes/other.scene.json", &err), err);
    const Json done = wait_done(e, started.result["job"]);
    CHECK(done["state"] == "done");
    CHECK(done["handOver"]["applied"] == false);
    CHECK(done["handOver"]["note"].get<std::string>().find("no longer 'scenes/main.scene.json'") != std::string::npos);
    CHECK(e.world().settings().lightmaps.empty());
    CHECK(stdfs::exists(p.dir / "scenes/main.lightmap.json"));  // the files are there for the scene they belong to
}

TEST_CASE("lightmap.bake: the same scene gives the same bytes on one thread and on four") {
    std::string manifestA, manifestB;
    std::vector<std::string> pagesA, pagesB;
    for (const char* threads : {"inline", "4"}) {
        CAPTURE(threads);
        TempProject p(std::string("det_") + threads);
        Engine e;
        std::string err;
        REQUIRE_MESSAGE(e.init(cfg(p, threads), nullptr, &err), err);
        Json args = small();
        args["denoiseRadius"] = 2;
        auto r = e.commands().call("lightmap.bake", args);
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        auto& manifest = std::string(threads) == "inline" ? manifestA : manifestB;
        auto& pages = std::string(threads) == "inline" ? pagesA : pagesB;
        manifest = p.read("scenes/main.lightmap.json");
        for (const std::string& f : p.files())
            if (f.size() > 4 && f.substr(f.size() - 4) == ".hdr") pages.push_back(f + "|" + p.read("scenes/" + f));
    }
    CHECK(!manifestA.empty());
    CHECK(manifestA == manifestB);
    REQUIRE(!pagesA.empty());
    CHECK(pagesA == pagesB);  // names (they carry the hash of the pixels) and bytes
}

TEST_CASE("lightmap.bake: a rebake replaces the old pages, and an unchanged scene rewrites nothing") {
    TempProject p("rebake");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    auto& c = e.commands();
    REQUIRE(c.call("lightmap.bake", small()).ok);
    const std::vector<std::string> first = p.files();
    const std::string manifest = p.read("scenes/main.lightmap.json");
    REQUIRE(c.call("lightmap.bake", small()).ok);
    CHECK(p.files() == first);
    CHECK(p.read("scenes/main.lightmap.json") == manifest);
    // Another seed is another noise: other pages, and the old ones are gone.
    auto r = c.call("lightmap.bake", small(Json::object({{"seed", 7}})));
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    const std::vector<std::string> second = p.files();
    CHECK(second.size() == first.size());
    CHECK(second != first);
    std::size_t hdr = 0;
    for (const std::string& f : second) hdr += f.size() > 4 && f.substr(f.size() - 4) == ".hdr";
    CHECK(hdr == r.result["pages"].size());
    CHECK(p.read("scenes/main.lightmap.json") != manifest);
}

TEST_CASE("lightmap.bake: a manifest that cannot be replaced keeps the old bake whole and says how to go on (Windows "
          "file rules)") {
    const bool before = fs::windows_rules();
    fs::set_windows_rules(true);
    TempProject p("locked");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    auto& c = e.commands();
    REQUIRE(c.call("lightmap.bake", small()).ok);
    const std::vector<std::string> files = p.files();
    const std::string manifest = p.read("scenes/main.lightmap.json");
    {
        // The editor's image viewer, an antivirus scan: the manifest is open, so it cannot be replaced.
        fs::ReadStream hold(p.dir / "scenes/main.lightmap.json", std::ios::binary);
        REQUIRE(hold.is_open());
        auto r = c.call("lightmap.bake", small(Json::object({{"seed", 3}})));
        CHECK_FALSE(r.ok);
        const std::string text = r.error.dump();
        CHECK_MESSAGE(text.find("main.lightmap.json") != std::string::npos, text);
        CHECK_MESSAGE(text.find("close it") != std::string::npos, text);
        CHECK_MESSAGE(text.find("`path`") != std::string::npos, text);
    }
    CHECK(p.read("scenes/main.lightmap.json") == manifest);  // the old manifest is whole
    CHECK(p.files() == files);                               // and the pages of the failed bake are not left behind
    // The suggested way out works: another manifest name.
    auto other = c.call("lightmap.bake", small(Json::object({{"seed", 3}, {"path", "scenes/second.lightmap.json"}})));
    CHECK_MESSAGE(other.ok, other.error.dump());
    fs::set_windows_rules(before);
}

TEST_CASE("lightmap bake plan: lights, the sky and the meshes of the scene are mapped as documented") {
    const std::string extra = R"(,
    { "id": "lamp", "components": { "Transform": { "position": [1, 3, 0] }, "Light": { "type": "point", "intensity": 5, "range": 10, "mode": "mixed", "color": "#ffff00" } } },
    { "id": "spot", "components": { "Transform": { "position": [0, 4, 0], "rotation": [-90, 0, 0] }, "Light": { "type": "spot", "intensity": 3, "range": 5, "spotAngle": 80, "innerAngle": 85, "mode": "baked" } } },
    { "id": "live", "components": { "Light": { "type": "point", "mode": "realtime" } } },
    { "id": "panel", "components": { "Transform": { "position": [0, 3, 2] }, "Light": { "type": "area", "shape": "disc", "size": [2, 1], "intensity": 4, "mode": "baked" } } },
    { "id": "ghost", "active": false, "components": { "MeshRenderer": { "mesh": "cube" }, "Light": { "type": "point", "mode": "baked" } } },
    { "id": "emitter", "components": { "Transform": { "position": [3, 1, 0] }, "MeshRenderer": { "mesh": "cube", "color": "#ff0000", "emissive": "#00ff00", "emissiveStrength": 2, "receiveGI": false, "castShadows": false } } }
)";
    TempProject p("plan", scene_text(extra));
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    lightmap_job::Options opt;
    auto plan =
        lightmap_job::make_plan(e.world(), std::string("scenes/main.scene.json"), opt,
                                (p.dir / "scenes/main.lightmap.json").generic_string(), "scenes/main.lightmap.json");
    REQUIRE_MESSAGE(plan.ok(), plan.error().message);
    // sun (baked), lamp (mixed), spot, panel: the realtime light and the inactive entity are left out.
    REQUIRE(plan->lights.size() == 4);
    std::map<BakeLightKind, int> kinds;
    for (const BakeLight& l : plan->lights) ++kinds[l.kind];
    CHECK(kinds[BakeLightKind::Directional] == 1);
    CHECK(kinds[BakeLightKind::Point] == 1);
    CHECK(kinds[BakeLightKind::Spot] == 1);
    CHECK(kinds[BakeLightKind::Area] == 1);
    for (const BakeLight& l : plan->lights) {
        if (l.kind == BakeLightKind::Directional) {
            CHECK(l.mode == BakeLightMode::Baked);
            CHECK(l.intensity == doctest::Approx(2));
            CHECK(l.direction.y < 0);  // pitched down
        } else if (l.kind == BakeLightKind::Point) {
            CHECK(l.mode == BakeLightMode::IndirectOnly);  // mixed: the direct light stays realtime
            CHECK(l.falloff == BakeFalloff::Engine);
            CHECK(l.range == doctest::Approx(10));
            CHECK(l.color.z == doctest::Approx(0).epsilon(0.01));
            CHECK(l.position.y == doctest::Approx(3));
        } else if (l.kind == BakeLightKind::Spot) {
            CHECK(l.falloff == BakeFalloff::Engine);
            CHECK(l.spotAngleDeg == doctest::Approx(80));
            CHECK(l.spotInnerDeg == doctest::Approx(80));  // never wider than the outer cone
            CHECK(l.direction.y == doctest::Approx(-1).epsilon(0.001));
        } else {
            CHECK(l.width == doctest::Approx(2 * 0.8862)
                                 .epsilon(0.001));  // a disc of diameter 2 becomes the square of the same area
            CHECK(l.height == doctest::Approx(2 * 0.8862).epsilon(0.001));
        }
    }
    bool disc = false;
    for (const std::string& w : plan->warnings) disc = disc || w.find("ghost") != std::string::npos;
    CHECK_FALSE(disc);  // an inactive entity is not mentioned
    // Meshes sorted by id; the emitter is geometry that shadows and lights but receives nothing.
    REQUIRE(plan->meshes.size() == 3);
    CHECK(plan->meshes[0].id == "box");
    CHECK(plan->meshes[1].id == "emitter");
    CHECK(plan->meshes[2].id == "floor");
    CHECK(plan->meshes[0].receiver);
    CHECK_FALSE(plan->meshes[1].receiver);
    CHECK_FALSE(plan->meshes[1].castsShadow);
    CHECK(plan->meshes[1].emissive.y == doctest::Approx(2.0f));
    CHECK(plan->meshes[1].emissive.x == doctest::Approx(0.0f));
    CHECK(plan->meshes[0].texelsPerMeter == doctest::Approx(16));
    // The ambient sky is the constant sky; the same scene gives the same settings hash, another seed another one.
    CHECK(plan->options.sky == lightmap_job::SkyChoice::Ambient);
    CHECK(plan->sky.zenith.x == doctest::Approx(plan->sky.horizon.x));
    CHECK(plan->sky.zenith.z > plan->sky.zenith.x);  // #404060 is bluish
    auto again =
        lightmap_job::make_plan(e.world(), std::string("scenes/main.scene.json"), opt,
                                (p.dir / "scenes/main.lightmap.json").generic_string(), "scenes/main.lightmap.json");
    REQUIRE(again.ok());
    CHECK(again->settingsHash == plan->settingsHash);
    opt.settings.seed = 5;
    auto seeded =
        lightmap_job::make_plan(e.world(), std::string("scenes/main.scene.json"), opt,
                                (p.dir / "scenes/main.lightmap.json").generic_string(), "scenes/main.lightmap.json");
    REQUIRE(seeded.ok());
    CHECK(seeded->settingsHash != plan->settingsHash);
    // Gradient sky takes skyColor and horizonColor.
    opt.settings.seed = 0;
    opt.sky = lightmap_job::SkyChoice::Gradient;
    e.world().settings().skyColor = Color{0, 0, 1, 1};
    e.world().settings().horizonColor = Color{1, 0, 0, 1};
    auto grad =
        lightmap_job::make_plan(e.world(), std::string("scenes/main.scene.json"), opt,
                                (p.dir / "scenes/main.lightmap.json").generic_string(), "scenes/main.lightmap.json");
    REQUIRE(grad.ok());
    CHECK(grad->sky.zenith.z == doctest::Approx(1));
    CHECK(grad->sky.horizon.x == doctest::Approx(1));
    CHECK(grad->sky.ground.x == doctest::Approx(0.55));
    // A physical sky cannot be evaluated: the plan says so instead of baking something else silently.
    e.world().settings().skyModel = SkyModel::Physical;
    opt.sky = lightmap_job::SkyChoice::Auto;
    auto phys =
        lightmap_job::make_plan(e.world(), std::string("scenes/main.scene.json"), opt,
                                (p.dir / "scenes/main.lightmap.json").generic_string(), "scenes/main.lightmap.json");
    REQUIRE(phys.ok());
    bool said = false;
    for (const std::string& w : phys->warnings) said = said || w.find("physical sky") != std::string::npos;
    CHECK(said);
}

TEST_CASE("lightmap bake plan: MeshRenderer.tint multiplies the baked albedo like color does") {
    const std::string extra = R"(,
    { "id": "tinted", "components": { "Transform": { "position": [3, 1, 0] }, "MeshRenderer": { "mesh": "cube", "color": [1, 1, 1, 1], "tint": [0.5, 1, 0, 1] } } }
)";
    TempProject p("plan_tint", scene_text(extra));
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    lightmap_job::Options opt;
    auto plan =
        lightmap_job::make_plan(e.world(), std::string("scenes/main.scene.json"), opt,
                                (p.dir / "scenes/main.lightmap.json").generic_string(), "scenes/main.lightmap.json");
    REQUIRE_MESSAGE(plan.ok(), plan.error().message);
    const lightmap_job::PlanMesh* found = nullptr;
    for (const auto& m : plan->meshes)
        if (m.id == "tinted") found = &m;
    REQUIRE(found != nullptr);
    CHECK(found->albedo.x < 0.9f);
    CHECK(found->albedo.y > 0.9f);
    CHECK(found->albedo.z < 0.01f);
}

TEST_CASE("lightmap bake plan: the environment map is rotated like the renderer rotates it") {
    // The renderer looks the picture up with hdri_uv; the baker with u = 0.5 + atan2(z, x) / 2pi + rotationDeg / 360. The plan's rotation makes
    // them the same lookup for every direction and every SceneSettings.environmentRotation.
    for (float rotation : {0.0f, 37.0f, 90.0f, 180.0f, -75.0f, 400.0f}) {
        CAPTURE(rotation);
        const float baker = lightmap_job::baker_rotation_for_environment(rotation);
        for (int i = 0; i < 16; ++i) {
            for (int j = 1; j < 8; ++j) {
                const float az = float(i) / 16.0f * 6.2831853f, el = (float(j) / 8.0f - 0.5f) * 3.14159f;
                const float x = std::cos(el) * std::cos(az), y = std::sin(el), z = std::cos(el) * std::sin(az);
                float u = 0, v = 0;
                hdri_uv(x, y, z, rotation, u, v);
                double bu = 0.5 + std::atan2(double(z), double(x)) / 6.283185307179586 + double(baker) / 360.0;
                bu -= std::floor(bu);
                double diff = std::fabs(bu - double(u));
                diff = std::min(diff, 1.0 - diff);
                CHECK(diff < 1e-4);
            }
        }
    }
}

TEST_CASE("lightmap bake plan: an environment map is used, a missing or malformed one is refused with what to do") {
    TempProject p(
        "hdri",
        scene_text("",
                   R"("environmentMap": "assets/sky.hdr", "environmentIntensity": 1.5, "environmentRotation": 30)"));
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    lightmap_job::Options opt;
    auto plan =
        lightmap_job::make_plan(e.world(), std::string("scenes/main.scene.json"), opt,
                                (p.dir / "scenes/main.lightmap.json").generic_string(), "scenes/main.lightmap.json");
    REQUIRE_MESSAGE(plan.ok(), plan.error().message);
    CHECK(plan->options.sky == lightmap_job::SkyChoice::Environment);
    CHECK(plan->environmentMap == "assets/sky.hdr");
    CHECK(plan->environmentScale == doctest::Approx(1.5));
    CHECK(plan->environmentRotation == doctest::Approx(120));
    // The file is missing: the bake says so (and writes nothing).
    auto r = e.commands().call("lightmap.bake", small());
    CHECK_FALSE(r.ok);
    CHECK(r.error.dump().find("sky.hdr") != std::string::npos);
    CHECK(p.files().size() == 2);
    // A picture with the wrong shape.
    auto img = ImageF::create(8, 8, 3);
    REQUIRE(img.ok());
    REQUIRE(save_hdr(*img, (p.dir / "assets/sky.hdr").generic_string()).ok());
    auto wrong = e.commands().call("lightmap.bake", small());
    CHECK_FALSE(wrong.ok);
    CHECK(wrong.error.dump().find("equirectangular") != std::string::npos);
    // A good one lights the scene: compared with no sky at all, the gain is the sky's colour (the sun adds the same to every channel).
    auto sums = [&](Json args) {
        auto baked = e.commands().call("lightmap.bake", args);
        REQUIRE_MESSAGE(baked.ok, baked.error.dump());
        auto manifest = load_lightmap_manifest("scenes/main.lightmap.json");
        REQUIRE(manifest.ok());
        std::array<double, 3> total{};
        for (const LightmapPage& pg : manifest->pages) {
            auto page = load_hdr(pg.file);
            REQUIRE(page.ok());
            for (std::size_t i = 0; i + 2 < page->data.size(); i += 3)
                for (std::size_t k = 0; k < 3; ++k) total[k] += page->data[i + k];
        }
        return total;
    };
    auto sky = ImageF::create(32, 16, 3);
    REQUIRE(sky.ok());
    for (int y = 0; y < 16; ++y)
        for (int x = 0; x < 32; ++x) {
            float* px = sky->at(x, y);
            px[0] = 0.2f;
            px[1] = 0.3f;
            px[2] = 1.0f;
        }
    REQUIRE(save_hdr(*sky, (p.dir / "assets/sky.hdr").generic_string()).ok());
    const auto without = sums(small(Json::object({{"bounces", 0}, {"sky", "none"}})));
    const auto with = sums(small(Json::object({{"bounces", 0}})));
    CHECK(with[0] - without[0] > 1.0);
    CHECK(with[2] - without[2] > 3.0 * (with[0] - without[0]));
}

TEST_CASE("lightmap.bake: a LightProbeGroup is baked in the same job, listed in the result and the manifest") {
    const std::string group =
        R"(, { "id": "probes", "name": "probes", "components": { "Transform": { "position": [0, 1, 0] }, "LightProbeGroup": { "size": [4, 2, 4], "spacing": 2, "points": [[0, 0.5, 0]] } } })";
    TempProject p("probes", scene_text(group));
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    auto r = e.commands().call("lightmap.bake", small());
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    REQUIRE(r.result.contains("probes"));
    const Json& pr = r.result["probes"];
    CHECK(pr["count"] == 3 * 2 * 3 + 1);   // the grid (4 x 2 x 4 m at 2 m: 3 x 2 x 3) and the point
    CHECK(pr["invalid"].get<int>() >= 1);  // the point sits in the box (a unit cube at y = 0.5)
    REQUIRE(pr["groups"].size() == 2);     // the grid and the points are two groups of the same entity
    CHECK(pr["groups"][0]["id"] == "probes");

    auto manifest = load_lightmap_manifest("scenes/main.lightmap.json");
    REQUIRE_MESSAGE(manifest.ok(), manifest.error().message);
    CHECK(manifest->probes.file == pr["file"].get<std::string>());
    CHECK(manifest->probes.count == pr["count"].get<int>());
    CHECK(manifest->probes.invalid == pr["invalid"].get<int>());
    auto set = load_probe_set(manifest->probes.file);
    REQUIRE_MESSAGE(set.ok(), set.error().message);
    CHECK(int(set->size()) == manifest->probes.count);
    CHECK(set->baked());
    CHECK(int(set->invalid_count()) == manifest->probes.invalid);
    // A rebake of the unchanged scene keeps one probe file next to the pages.
    auto again = e.commands().call("lightmap.bake", small());
    REQUIRE_MESSAGE(again.ok, again.error.dump());
    CHECK(again.result["probes"]["file"] == pr["file"]);
    int probeFiles = 0;
    for (const std::string& f : p.files())
        if (f.size() > 7 && f.substr(f.size() - 7) == ".probes") ++probeFiles;
    CHECK(probeFiles == 1);
    e.shutdown();
}

TEST_CASE("lightmap.bake: a scene without a LightProbeGroup has no probes key and no probe file") {
    TempProject plain("noprobes");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(plain), nullptr, &err), err);
    auto r = e.commands().call("lightmap.bake", small());
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK_FALSE(r.result.contains("probes"));
    auto m = load_lightmap_manifest("scenes/main.lightmap.json");
    REQUIRE_MESSAGE(m.ok(), m.error().message);
    CHECK(m->probes.file.empty());
    for (const std::string& f : plain.files()) CHECK(f.find(".probes") == std::string::npos);
    e.shutdown();
}

TEST_CASE("lightmap.bake: a LightProbeGroup with a mistake stops the bake with its field and a hint") {
    const std::string group =
        R"(, { "id": "probes", "name": "probes", "components": { "LightProbeGroup": { "size": [400, 400, 400], "spacing": 0.5 } } })";
    TempProject p("probesbad", scene_text(group));
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    auto r = e.commands().call("lightmap.bake", small());
    REQUIRE_FALSE(r.ok);
    const std::string text = r.error.dump();
    CHECK(text.find("probes") != std::string::npos);
    CHECK(text.find("per group") != std::string::npos);
    CHECK(text.find("spacing") != std::string::npos);
    CHECK(e.world().settings().lightmaps.empty());
    e.shutdown();
}

namespace {
std::size_t count_files(const TempProject& p, const std::string& suffix) {
    std::size_t n = 0;
    for (const std::string& f : p.files())
        if (f.size() > suffix.size() && f.substr(f.size() - suffix.size()) == suffix) ++n;
    return n;
}
}  // namespace

TEST_CASE("lightmap.bake: a page or probe file that could not be deleted (open elsewhere on Windows) is swept by the "
          "next bake") {
    const bool before = fs::windows_rules();
    fs::set_windows_rules(true);
    const std::string group =
        R"(, { "id": "probes", "name": "probes", "components": { "Transform": { "position": [0, 1, 0] }, "LightProbeGroup": { "size": [4, 2, 4], "spacing": 2 } } })";
    TempProject p("sweep", scene_text(group));
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    auto& c = e.commands();
    // Files that look like nothing of this manifest's: never touched.
    std::ofstream(p.dir / "scenes/main.lightmap.v2.0123abcd.0.hdr", std::ios::binary) << "other";
    std::ofstream(p.dir / "scenes/main.lightmap.notes.txt", std::ios::binary) << "notes";
    std::ofstream(p.dir / "scenes/main.lightmap.0123abcd.x.hdr", std::ios::binary) << "not a page";
    REQUIRE(c.call("lightmap.bake", small()).ok);
    std::string heldPage, heldProbes;
    for (const std::string& f : p.files()) {
        if (f.rfind("main.lightmap.", 0) != 0) continue;
        if (f.size() > 4 && f.substr(f.size() - 4) == ".hdr" && f.find("v2") == std::string::npos &&
            f.find(".x.") == std::string::npos && heldPage.empty())
            heldPage = f;
        if (f.size() > 7 && f.substr(f.size() - 7) == ".probes") heldProbes = f;
    }
    REQUIRE_FALSE(heldPage.empty());
    REQUIRE_FALSE(heldProbes.empty());
    {
        // A viewer has both open: the next bake cannot delete them, and leaves them behind.
        fs::ReadStream holdPage(p.dir / "scenes" / heldPage, std::ios::binary);
        fs::ReadStream holdProbes(p.dir / "scenes" / heldProbes, std::ios::binary);
        REQUIRE(holdPage.is_open());
        REQUIRE(holdProbes.is_open());
        auto r = c.call("lightmap.bake", small(Json::object({{"seed", 7}})));
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        CHECK(stdfs::exists(p.dir / "scenes" / heldPage));  // the orphans
        CHECK(stdfs::exists(p.dir / "scenes" / heldProbes));
        CHECK(r.result["probes"]["file"].get<std::string>() != "scenes/" + heldProbes);
    }
    // Closed again: the next bake finds them by their names and deletes them, and keeps what its own manifest lists.
    auto last = c.call("lightmap.bake", small(Json::object({{"seed", 9}})));
    REQUIRE_MESSAGE(last.ok, last.error.dump());
    CHECK_FALSE(stdfs::exists(p.dir / "scenes" / heldPage));
    CHECK_FALSE(stdfs::exists(p.dir / "scenes" / heldProbes));
    CHECK(count_files(p, ".probes") == 1);
    CHECK(count_files(p, ".hdr") ==
          last.result["pages"].size() + 2);  // its pages and the two files that are not its own
    for (const Json& page : last.result["pages"]) {
        const std::string file = page.is_string() ? page.get<std::string>() : page["file"].get<std::string>();
        CHECK(stdfs::exists(p.dir / file));
    }
    CHECK(stdfs::exists(p.dir / "scenes" / "main.lightmap.v2.0123abcd.0.hdr"));
    CHECK(stdfs::exists(p.dir / "scenes" / "main.lightmap.notes.txt"));
    CHECK(stdfs::exists(p.dir / "scenes" / "main.lightmap.0123abcd.x.hdr"));
    CHECK(stdfs::exists(p.dir / "scenes" / "main.lightmap.json"));
    fs::set_windows_rules(before);
    e.shutdown();
}

TEST_CASE("lightmap jobs: only the last 8 finished jobs are kept, whether or not anybody asked for their status "
          "(a bake with nothing to apply)") {
    TempProject p("prune");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p, "inline"), nullptr, &err),
                    err);  // inline: bake_start returns with the job finished, nobody has asked
    auto& c = e.commands();
    std::vector<std::string> ids;
    for (int i = 0; i < 12; ++i) {
        auto started = c.call("lightmap.bake_start", small(Json::object({{"apply", false}})));
        REQUIRE_MESSAGE(started.ok, started.error.dump());
        ids.push_back(started.result["job"]);
    }
    // The oldest are forgotten and say so (no status call has pruned anything: bake_start did); the newest answer.
    for (int i = 0; i < 3; ++i) {
        auto old = c.call("lightmap.bake_status", Json::object({{"job", ids[std::size_t(i)]}}));
        CHECK_FALSE(old.ok);
        CHECK(old.error.dump().find("finished jobs are kept") != std::string::npos);
    }
    for (int i = 10; i < 12; ++i)
        CHECK(c.call("lightmap.bake_status", Json::object({{"job", ids[std::size_t(i)]}})).ok);
    e.shutdown();
}

TEST_CASE("lightmap commands: while the editor plays, a bake is refused and a finished one is not applied to the play "
          "world") {
    TempProject p("play");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    auto& c = e.commands();
    // A bake that started before Play and ends while the game runs.
    auto started = c.call("lightmap.bake_start", small());
    REQUIRE_MESSAGE(started.ok, started.error.dump());
    e.set_play_world(true);
    auto sync = c.call("lightmap.bake", small());
    REQUIRE_FALSE(sync.ok);
    CHECK(sync.error.dump().find("game_running") != std::string::npos);
    CHECK(sync.error.dump().find("Stop") != std::string::npos);
    auto again = c.call("lightmap.bake_start", small());
    REQUIRE_FALSE(again.ok);
    CHECK(again.error.dump().find("game_running") != std::string::npos);
    const Json done = wait_done(e, started.result["job"]);
    CHECK(done["state"] == "done");
    CHECK(done["handOver"]["applied"] == false);
    CHECK(done["handOver"]["note"].get<std::string>().find("Stop the game") != std::string::npos);
    CHECK(e.world().settings().lightmaps.empty());  // the play world was not written
    e.set_play_world(false);
    auto after = c.call("lightmap.bake", small());
    CHECK_MESSAGE(after.ok, after.error.dump());
    CHECK(e.world().settings().lightmaps == "scenes/main.lightmap.json");
    e.shutdown();
}

TEST_CASE("lightmap jobs: a finished bake whose apply nobody handed over yet is not pruned") {
    TempProject p("keepapply");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p, "inline"), nullptr, &err), err);  // inline: bake_start returns with the job finished
    auto& c = e.commands();
    std::vector<std::string> ids;
    for (int i = 0; i < 12; ++i) {  // more than the 8 finished jobs kept, none consulted, all with apply (the default)
        auto started = c.call("lightmap.bake_start", small());
        REQUIRE_MESSAGE(started.ok, started.error.dump());
        ids.push_back(started.result["job"]);
    }
    auto first = c.call("lightmap.bake_status", Json::object({{"job", ids[0]}}));
    REQUIRE_MESSAGE(first.ok, first.error.dump());
    CHECK(first.result["handOver"]["applied"] == true);
    CHECK(e.world().settings().lightmaps == "scenes/main.lightmap.json");
    e.shutdown();
}

TEST_CASE("lightmap jobs: with no worker threads the first status answers a finished job") {
    TempProject p("inline");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p, "0"), nullptr, &err), err);
    auto& c = e.commands();
    auto started = c.call("lightmap.bake_start", small());
    REQUIRE_MESSAGE(started.ok, started.error.dump());
    auto status = c.call("lightmap.bake_status", Json::object({{"job", started.result["job"]}}));
    REQUIRE_MESSAGE(status.ok, status.error.dump());
    CHECK(status.result["state"] == "done");  // never "running": there is nobody to run it while the caller waits
    CHECK(status.result["handOver"]["applied"] == true);
    e.shutdown();
}

namespace {

// The sum of every value of the pages the manifest lists.
double page_sum(const std::string& manifestPath) {
    auto manifest = load_lightmap_manifest(manifestPath);
    REQUIRE_MESSAGE(manifest.ok(), manifest.error().message);
    double sum = 0;
    for (const LightmapPage& pg : manifest->pages) {
        auto img = load_hdr(pg.file);
        REQUIRE_MESSAGE(img.ok(), img.error().message);
        for (float v : img->data) sum += v;
    }
    return sum;
}

}  // namespace

TEST_CASE("lightmap.bake device: the CPU is the default and says so; auto and gpu say which device baked, and why not "
          "the GPU") {
    TempProject p("device");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    auto& c = e.commands();
    auto cpu = c.call("lightmap.bake", small());
    REQUIRE_MESSAGE(cpu.ok, cpu.error.dump());
    CHECK(cpu.result["device"]["requested"] == "cpu");
    CHECK(cpu.result["device"]["used"] == "cpu");
    CHECK(cpu.result["device"]["note"] == "");
    const double cpuSum = page_sum("scenes/main.lightmap.json");
    const std::string cpuHash = cpu.result["settingsHash"].get<std::string>();

    // auto: the GPU when this machine traces rays (Metal on a Mac without a window), else the CPU with the reason as a note and a warning.
    auto autoBake = c.call("lightmap.bake", small(Json::object({{"device", "auto"}})));
    REQUIRE_MESSAGE(autoBake.ok, autoBake.error.dump());
    const std::string used = autoBake.result["device"]["used"].get<std::string>();
    MESSAGE("auto baked on " << autoBake.result["device"].dump());
    CHECK(autoBake.result["device"]["requested"] == "auto");
    CHECK(autoBake.result["settingsHash"].get<std::string>() !=
          cpuHash);  // another device is another bake (the status sees it)
    if (used == "cpu") {
        const std::string note = autoBake.result["device"]["note"].get<std::string>();
        CHECK_MESSAGE(note.find("baked on the CPU") != std::string::npos, note);
        CHECK(autoBake.result["warnings"].dump().find("baked on the CPU") != std::string::npos);
        // The GPU was asked for by name: an error that says why and what to do. Not when "auto" left a software rasteriser out (WARP,
        // lavapipe on a CI machine): "gpu" would run the kernel on it, and no test does that.
        if (note.find("software") != std::string::npos) return;
        auto gpu = c.call("lightmap.bake", small(Json::object({{"device", "gpu"}})));
        if (!gpu.ok) {
            CHECK(gpu.error.dump().find("device \\\"gpu\\\"") != std::string::npos);
            CHECK(gpu.error.dump().find("cpu") != std::string::npos);
        }
    } else {
        CHECK(used == "gpu");
        CHECK(autoBake.result["device"]["name"].get<std::string>().size() > 0);
        CHECK(autoBake.result["device"]["note"] == "");
        // The same scene, the same random numbers: the light on the pages is the CPU's up to the GPU's rounding.
        const double gpuSum = page_sum("scenes/main.lightmap.json");
        CHECK(gpuSum == doctest::Approx(cpuSum).epsilon(0.01));
    }
}

// ---- the GPU bake's device report, the failure of a tracer in the middle of a bake, and the helper process (M79-P5c) -------------------------------

#include "lightmap_bake_helper.h"

namespace {

// A tracer that fills every texel with a constant and fails once `failAfter` texels were traced: what the GPU does when a driver resets the device in
// the middle of a bake. failAfter 0 = never fails.
class FakeTracer final : public BakeTexelTracer {
public:
    explicit FakeTracer(std::uint64_t failAfter) : failAfter_(failAfter) {}
    Result<void> begin(const BakeTraceScene&) override { return {}; }
    Result<void> trace_atlas(std::uint64_t, const std::vector<BakeTraceTexel>& texels,
                             const BakeTraceProgressFn& progress, std::vector<float>& rgb) override {
        rgb.assign(texels.size() * 3, 0.25f);
        const std::uint64_t n = failAfter_ == 0 ? texels.size() : std::min<std::uint64_t>(texels.size(), failAfter_);
        if (progress && !progress(n)) return make_error("cancelled", "the bake was cancelled");
        if (n < texels.size())
            return make_error("the fake GPU lost its device after " + std::to_string(n) + " texels",
                              "Reset the graphics driver.");
        return {};
    }

private:
    std::uint64_t failAfter_;
};

// Gives the bake job a tracer of the test's own and never a helper process; puts both back at the end.
struct FakeGpu {
    explicit FakeGpu(std::uint64_t failAfter) {
        lightmap_job::set_helper_use(lightmap_job::HelperUse::Never);
        lightmap_job::set_tracer_opener([failAfter](bool) -> Result<lightmap_job::TracerHandle> {
            lightmap_job::TracerHandle h;
            h.tracer = std::make_unique<FakeTracer>(failAfter);
            h.deviceName = "Fake GPU";
            return h;
        });
    }
    ~FakeGpu() {
        lightmap_job::set_tracer_opener({});
        lightmap_job::set_helper_use(lightmap_job::HelperUse::Auto);
    }
};

// Sets an environment variable of this process for the test (a path in the tests below is ASCII).
struct EnvVar {
    std::string name;
    std::string old;
    bool had = false;
    EnvVar(const std::string& n, const std::string& value) : name(n) {
        if (const char* o = std::getenv(n.c_str())) {
            had = true;
            old = o;
        }
        set(value.c_str());
    }
    ~EnvVar() { set(had ? old.c_str() : nullptr); }
    void set(const char* v) {
#if defined(_WIN32)
        _putenv_s(name.c_str(), v ? v : "");
#else
        if (v)
            setenv(name.c_str(), v, 1);
        else
            unsetenv(name.c_str());
#endif
    }
};

// A scene with a light probe group and no mesh that gets lightmap texels (the box casts shadows and receives nothing).
std::string probes_only_scene() {
    return R"({
  "format": "factoria.scene/1",
  "settings": { "ambientLight": "#404060" },
  "entities": [
    { "id": "box", "name": "box", "components": { "Transform": { "position": [0, 0.5, 0] }, "MeshRenderer": { "mesh": "cube", "receiveGI": false } } },
    { "id": "sun", "name": "sun", "components": { "Transform": { "rotation": [-50, 30, 0] }, "Light": { "type": "directional", "intensity": 2, "mode": "baked" } } },
    { "id": "probes", "name": "probes", "components": { "Transform": { "position": [0, 1, 0] }, "LightProbeGroup": { "size": [4, 2, 4], "spacing": 2, "points": [] } } }
  ]
})";
}

Result<lightmap_job::Plan> plan_of(Engine& e, const TempProject& p, const Json& args = small()) {
    lightmap_job::Options opt;
    opt.texelsPerMeter = args.value("texelsPerMeter", 4.0);
    opt.maxPageSize = args.value("maxPageSize", 256);
    opt.settings.samples = args.value("samples", 8);
    opt.settings.shadowSamples = args.value("shadowSamples", 2);
    opt.settings.denoiseRadius = args.value("denoiseRadius", 0);
    const std::string device = args.value("device", std::string("cpu"));
    opt.device = device == "gpu"    ? lightmap_job::DeviceChoice::Gpu
                 : device == "auto" ? lightmap_job::DeviceChoice::Auto
                                    : lightmap_job::DeviceChoice::Cpu;
    return lightmap_job::make_plan(e.world(), std::string("scenes/main.scene.json"), opt,
                                   (p.dir / "scenes/main.lightmap.json").generic_string(), "scenes/main.lightmap.json");
}

}  // namespace

TEST_CASE("lightmap.bake_start device: gpu and auto bake on the GPU or on the CPU, and the result says which, where "
          "and why") {
    TempProject p("devicejob");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    auto& c = e.commands();
    for (const char* device : {"auto", "gpu"}) {
        auto start = c.call("lightmap.bake_start", small(Json::object({{"device", device}, {"apply", false}})));
        REQUIRE_MESSAGE(start.ok, start.error.dump());
        const Json done = wait_done(e, start.result["job"].get<std::string>());
        MESSAGE(device << ": " << done.dump());
        if (done["state"] == "failed") {
            // No GPU here that traces rays (and, for gpu, none at all): the error names the device and says what to do.
            REQUIRE(std::string(device) == "gpu");
            CHECK(done["error"].get<std::string>().find("device \"gpu\"") != std::string::npos);
            CHECK(done["hint"].get<std::string>().size() > 0);
            continue;
        }
        REQUIRE(done["state"] == "done");
        const Json& dev = done["result"]["device"];
        CHECK(dev["requested"] == device);
        const std::string used = dev["used"].get<std::string>();
        CHECK((used == "cpu" || used == "gpu"));
        CHECK(dev["name"].get<std::string>().size() > 0);
        CHECK((dev["process"] == "here" ||
               dev["process"] == "helper"));  // a helper when this process has a graphics context (a Mac)
        if (used == "cpu")
            CHECK(dev["note"].get<std::string>().find("baked on the CPU") != std::string::npos);
        else
            CHECK(dev["note"] == "");
        CHECK(done["result"]["pages"].size() >= 1);
    }
    e.shutdown();
}

TEST_CASE("lightmap.bake device: a tracer of the test traces the texels, and the result names it") {
    TempProject p("faketracer");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    const FakeGpu gpu(0);
    auto r = e.commands().call("lightmap.bake", small(Json::object({{"device", "auto"}})));
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["device"]["used"] == "gpu");
    CHECK(r.result["device"]["name"] == "Fake GPU");
    CHECK(r.result["device"]["note"] == "");
    CHECK(r.result["device"]["process"] == "here");
    e.shutdown();
}

TEST_CASE("lightmap.bake device: a GPU that fails in the middle of a bake - auto bakes on the CPU, gpu fails and "
          "writes nothing") {
    TempProject p("gpufail");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    auto& c = e.commands();
    auto cpu = c.call("lightmap.bake", small());
    REQUIRE_MESSAGE(cpu.ok, cpu.error.dump());
    const double cpuSum = page_sum("scenes/main.lightmap.json");
    REQUIRE(stdfs::remove(p.dir / "scenes/main.lightmap.json"));
    for (const std::string& f : p.files())
        if (f.size() > 4 && f.substr(f.size() - 4) == ".hdr") stdfs::remove(p.dir / "scenes" / f);

    const FakeGpu gpu(100);  // fails after 100 texels
    auto fallback = c.call("lightmap.bake", small(Json::object({{"device", "auto"}})));
    REQUIRE_MESSAGE(fallback.ok, fallback.error.dump());
    const Json& dev = fallback.result["device"];
    CHECK(dev["requested"] == "auto");
    CHECK(dev["used"] == "cpu");
    CHECK(dev["name"] == "CPU");
    const std::string note = dev["note"].get<std::string>();
    CHECK_MESSAGE(note.find("the GPU bake failed") != std::string::npos, note);
    CHECK_MESSAGE(note.find("fake GPU lost its device after 100 texels") != std::string::npos, note);
    CHECK(fallback.result["warnings"].dump().find("the GPU bake failed") != std::string::npos);
    // The CPU did the bake: the pages are the CPU's, bit for bit.
    CHECK(page_sum("scenes/main.lightmap.json") == cpuSum);

    // gpu was asked for by name: the failure is the answer, with the tracer's own words, and the bake of before stays.
    const std::string manifestBefore = p.read("scenes/main.lightmap.json");
    auto strict = c.call("lightmap.bake", small(Json::object({{"device", "gpu"}, {"seed", 5}})));
    REQUIRE_FALSE(strict.ok);
    CHECK(strict.error.dump().find("fake GPU lost its device after 100 texels") != std::string::npos);
    CHECK(p.read("scenes/main.lightmap.json") == manifestBefore);
    e.shutdown();
}

TEST_CASE(
    "lightmap.bake device: a scene with probes and no lightmap texels says it baked on the CPU, whatever the device") {
    TempProject p("probesonly", probes_only_scene());
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    const FakeGpu gpu(0);
    for (const char* device : {"gpu", "auto"}) {
        auto r = e.commands().call("lightmap.bake", small(Json::object({{"device", device}})));
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        CHECK(r.result["device"]["requested"] == device);
        CHECK(r.result["device"]["used"] == "cpu");
        CHECK(r.result["device"]["note"] == "no lightmap texels: only probes, baked on the CPU");
        CHECK(r.result["warnings"].dump().find("no lightmap texels: only probes, baked on the CPU") !=
              std::string::npos);
        CHECK(r.result["pages"].size() == 0);
        CHECK(r.result.contains("probes"));
    }
    // The CPU says nothing: it was what was asked for.
    auto cpu = e.commands().call("lightmap.bake", small());
    REQUIRE_MESSAGE(cpu.ok, cpu.error.dump());
    CHECK(cpu.result["device"]["note"] == "");
    e.shutdown();
}

TEST_CASE("lightmap bake helper: a helper that cannot start is the reason, never a crash - gpu fails with it, auto "
          "bakes on the CPU") {
    TempProject p("nohelper");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    const EnvVar exe("FA_FACTORIA_EXE",
                     (p.dir / "no-such-factoria").generic_string());  // a wrong override is not replaced
    CHECK(lightmap_job::helper_executable().empty());
    lightmap_job::set_helper_use(lightmap_job::HelperUse::Always);
    struct Reset {
        ~Reset() { lightmap_job::set_helper_use(lightmap_job::HelperUse::Auto); }
    } reset;

    auto strict = e.commands().call("lightmap.bake", small(Json::object({{"device", "gpu"}})));
    REQUIRE_FALSE(strict.ok);
    CHECK(strict.error.dump().find("device \\\"gpu\\\"") != std::string::npos);
    CHECK(strict.error.dump().find("was not found") != std::string::npos);

    auto fallback = e.commands().call("lightmap.bake", small(Json::object({{"device", "auto"}})));
    REQUIRE_MESSAGE(fallback.ok, fallback.error.dump());
    CHECK(fallback.result["device"]["used"] == "cpu");
    CHECK(fallback.result["device"]["process"] == "here");
    CHECK(fallback.result["device"]["note"].get<std::string>().find("baked on the CPU, the GPU bake could not run") !=
          std::string::npos);

    // The CPU never asks for a helper.
    auto cpu = e.commands().call("lightmap.bake", small());
    REQUIRE_MESSAGE(cpu.ok, cpu.error.dump());
    CHECK(cpu.result["device"]["note"] == "");
    e.shutdown();
}

TEST_CASE(
    "lightmap bake helper: only a bake that traces lightmap texels on a device other than the CPU wants a helper") {
    TempProject p("wanted");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    lightmap_job::set_helper_use(lightmap_job::HelperUse::Always);
    struct Reset {
        ~Reset() { lightmap_job::set_helper_use(lightmap_job::HelperUse::Auto); }
    } reset;
    auto gpu = plan_of(e, p, small(Json::object({{"device", "gpu"}})));
    REQUIRE_MESSAGE(gpu.ok(), gpu.error().message);
    CHECK(lightmap_job::helper_wanted(*gpu));
    auto cpu = plan_of(e, p);
    REQUIRE_MESSAGE(cpu.ok(), cpu.error().message);
    CHECK_FALSE(lightmap_job::helper_wanted(*cpu));
    lightmap_job::set_helper_use(lightmap_job::HelperUse::Never);
    CHECK_FALSE(lightmap_job::helper_wanted(*gpu));
    e.shutdown();
}

TEST_CASE(
    "lightmap bake plan: a plan survives its JSON and bakes the same bytes; a mistake in it gets a JSON pointer") {
    const std::string group =
        R"(, { "id": "probes", "name": "probes", "components": { "Transform": { "position": [0, 1, 0] }, "LightProbeGroup": { "size": [4, 2, 4], "spacing": 2, "points": [[0, 0.5, 0]] } } },
    { "id": "lamp", "components": { "Transform": { "position": [1, 3, 0] }, "Light": { "type": "point", "intensity": 5, "range": 10, "mode": "mixed" } } })";
    TempProject p("planjson", scene_text(group));
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    auto plan = plan_of(e, p);
    REQUIRE_MESSAGE(plan.ok(), plan.error().message);
    const Json text = lightmap_job::plan_to_json(*plan);
    auto parsed = parse_json(text.dump(), "<plan>");  // through the text the pipe carries
    REQUIRE_MESSAGE(parsed.ok(), parsed.error().message);
    auto back = lightmap_job::plan_from_json(*parsed);
    REQUIRE_MESSAGE(back.ok(), back.error().message);
    CHECK(lightmap_job::plan_to_json(*back).dump() == text.dump());
    CHECK(back->meshes.size() == plan->meshes.size());
    CHECK(back->lights.size() == plan->lights.size());
    CHECK(back->probes.size() == plan->probes.size());

    auto direct = lightmap_job::execute_here(*plan, {});
    REQUIRE_MESSAGE(direct.ok(), direct.error().message);
    const double directSum = page_sum("scenes/main.lightmap.json");
    const std::string probeFile = (*direct)["probes"]["file"].get<std::string>();
    auto viaJson = lightmap_job::execute_here(*back, {});
    REQUIRE_MESSAGE(viaJson.ok(), viaJson.error().message);
    CHECK(page_sum("scenes/main.lightmap.json") == directSum);
    CHECK((*viaJson)["settingsHash"] == (*direct)["settingsHash"]);
    CHECK((*viaJson)["probes"]["file"] == probeFile);  // the same bytes: the probe file is named after them
    CHECK((*viaJson)["pages"] == (*direct)["pages"]);

    // A mistake says where it is.
    Json broken = *parsed;
    broken["meshes"][0].erase("world");
    auto noWorld = lightmap_job::plan_from_json(broken);
    REQUIRE_FALSE(noWorld.ok());
    CHECK(noWorld.error().message.find("/meshes/0/world") != std::string::npos);
    broken = *parsed;
    broken["options"]["device"] = 7;
    auto badDevice = lightmap_job::plan_from_json(broken);
    REQUIRE_FALSE(badDevice.ok());
    CHECK(badDevice.error().message.find("/options/device") != std::string::npos);
    broken = *parsed;
    broken["lights"][0]["intensity"] = "bright";
    auto badLight = lightmap_job::plan_from_json(broken);
    REQUIRE_FALSE(badLight.ok());
    CHECK(badLight.error().message.find("/lights/0/intensity") != std::string::npos);
    CHECK_FALSE(lightmap_job::plan_from_json(Json::array()).ok());

    // A process that is not the helper of a bake refuses the internal command, whatever the plan (nothing is written, no job starts).
    auto notHelper = e.commands().call("lightmap.bake_plan_start", Json::object({{"plan", *parsed}}));
    REQUIRE_FALSE(notHelper.ok);
    CHECK(notHelper.error.dump().find("internal_command") != std::string::npos);
    CHECK(notHelper.error.dump().find("lightmap.bake_start") != std::string::npos);

    // The helper's session (run_in_helper sets this variable in the child) takes the same plan and refuses a broken one with the pointer.
    const EnvVar helperSession("FA_LIGHTMAP_HELPER_SESSION", "1");
    auto refused = e.commands().call("lightmap.bake_plan_start", Json::object({{"plan", broken}}));
    REQUIRE_FALSE(refused.ok);
    CHECK(refused.error.dump().find("/lights/0/intensity") != std::string::npos);
    auto started = e.commands().call("lightmap.bake_plan_start", Json::object({{"plan", *parsed}}));
    REQUIRE_MESSAGE(started.ok, started.error.dump());
    const Json done = wait_done(e, started.result["job"].get<std::string>());
    CHECK(done["state"] == "done");
    CHECK(done["result"]["device"]["process"] == "here");
    e.shutdown();
}

TEST_CASE("lightmap bake plan: a plan that writes outside the project, or has numbers out of range, is refused with a "
          "JSON pointer") {
    const std::string group =
        R"(, { "id": "probes", "name": "probes", "components": { "Transform": { "position": [0, 1, 0] }, "LightProbeGroup": { "size": [4, 2, 4], "spacing": 2 } } })";
    TempProject p("planguard", scene_text(group));
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    auto plan = plan_of(e, p);
    REQUIRE_MESSAGE(plan.ok(), plan.error().message);
    const Json good = lightmap_job::plan_to_json(*plan);
    REQUIRE_MESSAGE(lightmap_job::plan_from_json(good).ok(), "the plan of the test is valid");
    const EnvVar helperSession("FA_LIGHTMAP_HELPER_SESSION", "1");
    const stdfs::path outside = p.dir.parent_path() / "planguard_evil.lightmap.json";
    std::error_code ec;
    stdfs::remove(outside, ec);

    // The command: where the plan writes is the project's own write sandbox, the same as lightmap.bake's `path`.
    auto refuse = [&](Json plan, const std::string& pointer) {
        auto r = e.commands().call("lightmap.bake_plan_start", Json::object({{"plan", plan}}));
        CHECK_FALSE(r.ok);
        CHECK_MESSAGE(r.error.dump().find(pointer) != std::string::npos, pointer << " in " << r.error.dump());
        CHECK_MESSAGE(!r.error.value("hint", std::string()).empty(), "a hint in " << r.error.dump());
    };
    Json bad = good;
    bad["manifestAbs"] = fs::path_to_utf8(outside);  // an absolute path outside the project, project spelling untouched
    refuse(bad, "/plan/manifestAbs");
    bad = good;
    bad["manifestProject"] = "../planguard_evil.lightmap.json";
    bad["manifestAbs"] = fs::path_to_utf8(outside);
    refuse(bad, "outside");  // the sandbox's own error: path_outside_root
    bad = good;
    bad["manifestProject"] = fs::path_to_utf8(outside);
    bad["manifestAbs"] = fs::path_to_utf8(outside);
    refuse(bad, "/plan/manifestProject");
    bad = good;
    bad["manifestProject"] = "scenes/evil.json";
    bad["manifestAbs"] = fs::path_to_utf8(p.dir / "scenes" / "evil.json");
    refuse(bad, "/plan/manifestProject");
    bad = good;
    bad["manifestProject"] = "scenes/other.lightmap.json";  // inside the project, but not the file manifestAbs names
    refuse(bad, "/plan/manifestAbs");
    CHECK_FALSE(stdfs::exists(outside));
    CHECK_FALSE(stdfs::exists(p.dir / "scenes" / "evil.json"));

    // The numbers and indices of the plan.
    auto pointer_of = [&](const std::function<void(Json&)>& change) {
        Json j = good;
        change(j);
        auto r = lightmap_job::plan_from_json(j);
        return r.ok() ? std::string("<accepted>") : r.error().message;
    };
    REQUIRE(good["probes"]["groups"].size() == 1);
    CHECK(pointer_of([](Json& j) { j["probes"]["groups"][0]["count"] = 100000; }).find("/probes/groups/0") !=
          std::string::npos);
    CHECK(pointer_of([](Json& j) { j["probes"]["groups"][0]["first"] = -1; }).find("/probes/groups/0") !=
          std::string::npos);
    CHECK(pointer_of([](Json& j) { j["probes"]["groups"][0]["nx"] = 99; }).find("/probes/groups/0/count") !=
          std::string::npos);
    CHECK(pointer_of([](Json& j) { j["probes"]["groups"][0]["nz"] = 0; }).find("/probes/groups/0") !=
          std::string::npos);
    CHECK(pointer_of([](Json& j) { j["options"]["maxPageSize"] = 1000000; }).find("/options/maxPageSize") !=
          std::string::npos);
    CHECK(pointer_of([](Json& j) { j["options"]["texelsPerMeter"] = 1e9; }).find("/options/texelsPerMeter") !=
          std::string::npos);
    CHECK(pointer_of([](Json& j) { j["options"]["settings"]["samples"] = 0; }).find("/options/settings") !=
          std::string::npos);
    CHECK(pointer_of([](Json& j) { j["options"]["settings"]["bounces"] = 99; }).find("/bounces") != std::string::npos);
    CHECK(pointer_of([](Json& j) { j["options"]["settings"]["shadowSamples"] = 100000; }).find("/shadowSamples") !=
          std::string::npos);
    CHECK(pointer_of([](Json& j) {
              j["options"]["settings"]["denoiseSigma"] = std::numeric_limits<double>::infinity();
          }).find("/options/settings/denoiseSigma") != std::string::npos);
    CHECK(pointer_of([](Json& j) { j["options"]["settings"]["denoiseSigma"] = 1e300; }).find("denoiseSigma") !=
          std::string::npos);
    CHECK(pointer_of([](Json& j) {
              j["sky"]["intensity"] = std::numeric_limits<double>::quiet_NaN();
          }).find("/sky/intensity") != std::string::npos);
    CHECK(pointer_of([](Json& j) { j["environmentMap"] = "../../secret.hdr"; }).find("/environmentMap") !=
          std::string::npos);
    CHECK(pointer_of([](Json& j) { j["meshes"][0]["mesh"] = "C:/x/m.glb"; }).find("/meshes/0/mesh") !=
          std::string::npos);
    e.shutdown();
}

#if !defined(_WIN32)
#include <sys/types.h>

#include <cerrno>
#include <csignal>

namespace {

// A shell script that stands in for `factoria session` (the helper). It is written, closed and then run: no file is open for writing when it starts.
stdfs::path write_fake_factoria(const TempProject& p, const std::string& name, const std::string& body) {
    const stdfs::path file = p.dir / name;
    {
        std::ofstream out(file, std::ios::binary);
        out << "#!/bin/sh\n" << body;
    }
    stdfs::permissions(file, stdfs::perms::owner_all, stdfs::perm_options::add);
    return file;
}

// True when the process whose id the script wrote is gone (the helper ended before the job did); waits a little for a slow machine.
bool helper_gone(const stdfs::path& pidFile) {
    std::ifstream in(pidFile);
    long pid = 0;
    if (!(in >> pid) || pid <= 1) return false;
    for (int i = 0; i < 100; ++i) {
        if (::kill(pid_t(pid), 0) != 0 && errno == ESRCH) return true;
        std::this_thread::sleep_for(std::chrono::milliseconds(50));
    }
    return false;
}

struct HelperAlways {
    HelperAlways() { lightmap_job::set_helper_use(lightmap_job::HelperUse::Always); }
    ~HelperAlways() { lightmap_job::set_helper_use(lightmap_job::HelperUse::Auto); }
};

}  // namespace

TEST_CASE("lightmap bake helper: its progress is followed, a cancel reaches it, and it is gone when the job ends") {
    TempProject p("fakehelper");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    const stdfs::path pidFile = p.dir / "helper.pid";
    const stdfs::path script = write_fake_factoria(p, "fake-factoria", "echo $$ > \"" + pidFile.generic_string() + R"("
echo '{"ready":true}'
cancelled=0
while read line; do
  case "$line" in
    *lightmap.bake_plan_start*)  # only a child that was told it is the helper takes a plan
      if [ "$FA_LIGHTMAP_HELPER_SESSION" = 1 ]; then echo '{"ok":true,"result":{"job":"bake:1","state":"running"}}';
      else echo '{"ok":false,"error":{"message":"the helper session variable is not set"}}'; fi ;;
    *lightmap.bake_cancel*) cancelled=1; echo '{"ok":true,"result":{"state":"running"}}' ;;
    *lightmap.bake_status*)
      if [ "$cancelled" = 1 ]; then echo '{"ok":true,"result":{"state":"cancelled","error":"cancelled"}}';
      else echo '{"ok":true,"result":{"state":"running","phase":"trace","progress":0.5,"rays":1000}}'; fi ;;
    *session.quit*) exit 0 ;;
  esac
done
)");
    const EnvVar exe("FA_FACTORIA_EXE", script.generic_string());
    const HelperAlways always;
    auto& c = e.commands();
    auto start = c.call("lightmap.bake_start", small(Json::object({{"device", "auto"}, {"apply", false}})));
    REQUIRE_MESSAGE(start.ok, start.error.dump());
    const std::string job = start.result["job"].get<std::string>();
    // The progress the helper reports is the job's progress.
    const auto deadline = std::chrono::steady_clock::now() + std::chrono::seconds(120);
    Json seen;
    for (;;) {
        auto s = c.call("lightmap.bake_status", Json::object({{"job", job}}));
        REQUIRE_MESSAGE(s.ok, s.error.dump());
        seen = s.result;
        if (seen["state"] != "running" || seen["phase"] == "trace") break;
        REQUIRE(std::chrono::steady_clock::now() < deadline);
        std::this_thread::sleep_for(std::chrono::milliseconds(10));
    }
    REQUIRE_MESSAGE(seen["state"] == "running", seen.dump());
    CHECK(seen["phase"] == "trace");
    CHECK(seen["progress"].get<double>() == doctest::Approx(0.5));
    CHECK(seen["rays"] == 1000);
    // The cancel goes to the helper; the job ends cancelled, nothing is written and the helper is gone.
    auto cancel = c.call("lightmap.bake_cancel", Json::object({{"job", job}}));
    REQUIRE_MESSAGE(cancel.ok, cancel.error.dump());
    const Json done = wait_done(e, job);
    CHECK(done["state"] == "cancelled");
    CHECK(helper_gone(pidFile));
    for (const std::string& f : p.files()) CHECK(f.find("lightmap") == std::string::npos);
    e.shutdown();
}

TEST_CASE(
    "lightmap bake helper: a plan of megabytes written to a helper that does not read ends with a cancel, and the "
    "helper is started with no scene") {
    // Six groups of 41 x 5 x 41 probes (a group may hold 16384): the plan lists every probe, so the line is over a megabyte, far
    // over any pipe's buffer.
    std::string groups;
    for (int i = 0; i < 6; ++i)
        groups +=
            R"(, { "id": "probes)" + std::to_string(i) + R"(", "name": "probes)" + std::to_string(i) +
            R"(", "components": { "Transform": { "position": [0, 1, 0] }, "LightProbeGroup": { "size": [40, 4, 40], "spacing": 1 } } })";
    TempProject p("hugeplan", scene_text(groups));
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    const stdfs::path pidFile = p.dir / "helper.pid";
    const stdfs::path argsFile = p.dir / "helper.args";
    // Ready, then never reads its input again (a helper hung by a GPU reset): the write of the plan fills the pipe and blocks.
    const stdfs::path script = write_fake_factoria(p, "stuck-factoria",
                                                   "echo $$ > \"" + pidFile.generic_string() + "\"\necho \"$@\" > \"" +
                                                       argsFile.generic_string() +
                                                       R"("
echo '{"ready":true}'
exec sleep 600
)");
    const EnvVar exe("FA_FACTORIA_EXE", script.generic_string());
    const HelperAlways always;
    auto& c = e.commands();
    auto start = c.call("lightmap.bake_start", small(Json::object({{"device", "auto"}, {"apply", false}})));
    REQUIRE_MESSAGE(start.ok, start.error.dump());
    const std::string job = start.result["job"].get<std::string>();
    // The helper is up (it wrote its pid and its arguments before it said it was ready) and the job is stuck in the write.
    const auto deadline = std::chrono::steady_clock::now() + std::chrono::seconds(120);
    while (!stdfs::exists(argsFile) || stdfs::file_size(argsFile) == 0) {
        REQUIRE(std::chrono::steady_clock::now() < deadline);
        std::this_thread::sleep_for(std::chrono::milliseconds(10));
    }
    std::this_thread::sleep_for(std::chrono::milliseconds(300));
    auto status = c.call("lightmap.bake_status", Json::object({{"job", job}}));
    REQUIRE_MESSAGE(status.ok, status.error.dump());
    CHECK_MESSAGE(status.result["state"] == "running", status.result.dump());
    auto cancel = c.call("lightmap.bake_cancel", Json::object({{"job", job}}));
    REQUIRE_MESSAGE(cancel.ok, cancel.error.dump());
    const auto cancelledAt = std::chrono::steady_clock::now();
    const Json done = wait_done(e, job);
    CHECK_MESSAGE(done["state"] == "cancelled", done.dump());
    CHECK(std::chrono::steady_clock::now() - cancelledAt <
          std::chrono::seconds(60));  // not the 10 minutes of the sleep
    CHECK(helper_gone(pidFile));
    // The helper's command line: the project and no graphics and no scene (its session loads no scene and runs no script).
    std::ifstream in(argsFile);
    std::string args;
    std::getline(in, args);
    CHECK_MESSAGE(args.find("session") == 0, args);
    CHECK_MESSAGE(args.find("--no-graphics") != std::string::npos, args);
    CHECK_MESSAGE(args.find("--no-scene") != std::string::npos, args);
    for (const std::string& f : p.files()) CHECK(f.find("lightmap") == std::string::npos);
    e.shutdown();
}

TEST_CASE(
    "lightmap bake helper: a plan of megabytes arrives whole, and a cancel during the wait for the helper's answer "
    "ends the bake") {
    std::string groups;
    for (int i = 0; i < 6; ++i)
        groups +=
            R"(, { "id": "probes)" + std::to_string(i) + R"(", "name": "probes)" + std::to_string(i) +
            R"(", "components": { "Transform": { "position": [0, 1, 0] }, "LightProbeGroup": { "size": [40, 4, 40], "spacing": 1 } } })";
    TempProject p("hugeplanread", scene_text(groups));
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    const stdfs::path pidFile = p.dir / "helper.pid";
    const stdfs::path planFile = p.dir / "helper.plan";
    // Reads the whole plan line (a file of its own), then never answers: the parent waits for the answer.
    const stdfs::path script = write_fake_factoria(p, "silent-factoria",
                                                   "echo $$ > \"" + pidFile.generic_string() + R"("
echo '{"ready":true}'
head -n 1 > ")" + planFile.generic_string() + R"(.tmp"
mv ")" + planFile.generic_string() + R"(.tmp" ")" + planFile.generic_string() +
                                                       R"("
exec sleep 600
)");
    const EnvVar exe("FA_FACTORIA_EXE", script.generic_string());
    const HelperAlways always;
    auto& c = e.commands();
    auto start = c.call("lightmap.bake_start", small(Json::object({{"device", "auto"}, {"apply", false}})));
    REQUIRE_MESSAGE(start.ok, start.error.dump());
    const std::string job = start.result["job"].get<std::string>();
    const auto deadline = std::chrono::steady_clock::now() + std::chrono::seconds(120);
    while (!stdfs::exists(planFile)) {
        REQUIRE(std::chrono::steady_clock::now() < deadline);
        std::this_thread::sleep_for(std::chrono::milliseconds(10));
    }
    // The child took the whole line: it ends with the newline and parses as one request (a cut plan would not).
    std::ifstream in(planFile, std::ios::binary);
    std::string line((std::istreambuf_iterator<char>(in)), std::istreambuf_iterator<char>());
    // The parent's own plan, serialized the way the helper's request is: the helper got exactly those bytes (not a number picked by eye).
    // (the bake resolves the manifest's folder: /var is /private/var on a Mac)
    lightmap_job::Options opt;
    opt.texelsPerMeter = 4.0;
    opt.maxPageSize = 256;
    opt.settings.samples = 8;
    opt.settings.shadowSamples = 2;
    opt.settings.denoiseRadius = 0;
    opt.device = lightmap_job::DeviceChoice::Auto;
    auto own = lightmap_job::make_plan(e.world(), std::string("scenes/main.scene.json"), opt,
                                       (stdfs::canonical(p.dir) / "scenes/main.lightmap.json").generic_string(),
                                       "scenes/main.lightmap.json");
    REQUIRE_MESSAGE(own.ok(), own.error().message);
    const std::string expected = Json::object({{"command", "lightmap.bake_plan_start"},
                                               {"args", Json::object({{"plan", lightmap_job::plan_to_json(*own)}})}})
                                     .dump() +
                                 "\n";
    CHECK(expected.size() > 500000);  // the scene really makes a plan far over any pipe's buffer
    CHECK(line.size() == expected.size());
    REQUIRE(!line.empty());
    CHECK(line.back() == '\n');
    auto parsed = parse_json(line, "<the plan the helper read>");
    REQUIRE_MESSAGE(parsed.ok(), "the plan the helper read is not JSON");
    CHECK((*parsed)["command"] == "lightmap.bake_plan_start");
    auto cancel = c.call("lightmap.bake_cancel", Json::object({{"job", job}}));
    REQUIRE_MESSAGE(cancel.ok, cancel.error.dump());
    const auto cancelledAt = std::chrono::steady_clock::now();
    const Json done = wait_done(e, job);
    CHECK_MESSAGE(done["state"] == "cancelled", done.dump());
    CHECK(std::chrono::steady_clock::now() - cancelledAt <
          std::chrono::seconds(30));  // not the 10 minutes of the sleep
    CHECK(helper_gone(pidFile));
    e.shutdown();
}

TEST_CASE("lightmap bake helper: a cancel ends the wait for a helper that never says it is ready") {
    TempProject p("neverready");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    const stdfs::path pidFile = p.dir / "helper.pid";
    // Starts and prints nothing (a helper stuck loading): the parent waits for the first line, up to two minutes.
    const stdfs::path script =
        write_fake_factoria(p, "mute-factoria", "echo $$ > \"" + pidFile.generic_string() + "\"\nexec sleep 600\n");
    const EnvVar exe("FA_FACTORIA_EXE", script.generic_string());
    const HelperAlways always;
    auto& c = e.commands();
    auto start = c.call("lightmap.bake_start", small(Json::object({{"device", "auto"}, {"apply", false}})));
    REQUIRE_MESSAGE(start.ok, start.error.dump());
    const std::string job = start.result["job"].get<std::string>();
    const auto deadline = std::chrono::steady_clock::now() + std::chrono::seconds(120);
    while (!stdfs::exists(pidFile) || stdfs::file_size(pidFile) == 0) {
        REQUIRE(std::chrono::steady_clock::now() < deadline);
        std::this_thread::sleep_for(std::chrono::milliseconds(10));
    }
    std::this_thread::sleep_for(std::chrono::milliseconds(200));
    auto status = c.call("lightmap.bake_status", Json::object({{"job", job}}));
    REQUIRE_MESSAGE(status.ok, status.error.dump());
    CHECK_MESSAGE(status.result["state"] == "running", status.result.dump());
    auto cancel = c.call("lightmap.bake_cancel", Json::object({{"job", job}}));
    REQUIRE_MESSAGE(cancel.ok, cancel.error.dump());
    const auto cancelledAt = std::chrono::steady_clock::now();
    const Json done = wait_done(e, job);
    CHECK_MESSAGE(done["state"] == "cancelled", done.dump());
    CHECK(std::chrono::steady_clock::now() - cancelledAt <
          std::chrono::seconds(30));  // not the 120 s of the ready wait
    CHECK(helper_gone(pidFile));
    for (const std::string& f : p.files()) CHECK(f.find("lightmap") == std::string::npos);
    e.shutdown();
}

TEST_CASE("lightmap bake helper: a helper that dies or never starts leaves this process untouched - gpu fails with the "
          "reason, auto "
          "bakes on the CPU") {
    TempProject p("deadhelper");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    const HelperAlways always;
    auto& c = e.commands();
    const stdfs::path pidFile = p.dir / "helper.pid";
    // Dies in the middle of the bake (a driver crash, a GPU reset): killed by a signal after it took the plan.
    const stdfs::path crashing =
        write_fake_factoria(p, "crashing-factoria", "echo $$ > \"" + pidFile.generic_string() + R"("
echo '{"ready":true}'
read line
echo '{"ok":true,"result":{"job":"bake:1","state":"running"}}'
read line
kill -9 $$
)");
    // Ends before it is ready (a project it cannot open).
    const stdfs::path unready =
        write_fake_factoria(p, "unready-factoria", "echo 'cannot open the project' >&2\nexit 3\n");
    struct Case {
        stdfs::path script;
        const char* reason;
    };
    for (const Case& k : {Case{crashing, "the helper process stopped"}, Case{unready, "ended before it was ready"}}) {
        const EnvVar exe("FA_FACTORIA_EXE", k.script.generic_string());
        auto strict = c.call("lightmap.bake", small(Json::object({{"device", "gpu"}})));
        REQUIRE_FALSE(strict.ok);
        const std::string text = strict.error.dump();
        CHECK_MESSAGE(text.find("device \\\"gpu\\\"") != std::string::npos, text);
        CHECK_MESSAGE(text.find(k.reason) != std::string::npos, text);
        auto fallback = c.call("lightmap.bake", small(Json::object({{"device", "auto"}})));
        REQUIRE_MESSAGE(fallback.ok, fallback.error.dump());
        CHECK(fallback.result["device"]["used"] == "cpu");
        CHECK(fallback.result["device"]["process"] == "here");
        const std::string note = fallback.result["device"]["note"].get<std::string>();
        CHECK_MESSAGE(note.find("baked on the CPU, the GPU bake could not run") != std::string::npos, note);
        CHECK_MESSAGE(note.find(k.reason) != std::string::npos, note);
        CHECK(fallback.result["pages"].size() >= 1);  // the CPU wrote the bake
    }
    CHECK(helper_gone(pidFile));
    e.shutdown();
}
#endif

namespace {

// A ProbeVolume beside the scene of scene_text(), with the fields given.
std::string volume_entity(const std::string& fields = R"("minSpacing": 2, "maxSpacing": 4)") {
    return R"(, { "id": "gi", "name": "gi", "components": { "ProbeVolume": { )" + fields + " } } }";
}

}  // namespace

TEST_CASE(
    "lightmap.bake: a ProbeVolume is baked into the probe file, as probes.preview placed it, the same bytes again") {
    TempProject p("volume", scene_text(volume_entity()));
    std::string firstFile, firstBytes;
    {
        Engine e;
        std::string err;
        REQUIRE_MESSAGE(e.init(cfg(p, "1"), nullptr, &err), err);
        auto preview = e.commands().call("probes.preview", Json::object());
        REQUIRE_MESSAGE(preview.ok, preview.error.dump());
        REQUIRE(preview.result["volumes"].size() == 1);
        CHECK(preview.result["volumes"][0]["id"] == "gi");
        CHECK(preview.result["probes"].get<int>() >= 64);
        CHECK(preview.result["bytes"].get<double>() > 64 * 300);
        CHECK(p.files().size() == 2);  // a preview writes nothing

        auto r = e.commands().call("lightmap.bake", small());
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        const Json& pr = r.result["probes"];
        REQUIRE(pr["volumes"].size() == 1);
        CHECK(pr["volumes"][0]["probes"] == preview.result["probes"]);
        CHECK(pr["volumes"][0]["bricks"] == preview.result["volumes"][0]["bricks"]);
        CHECK(pr["count"] == 0);  // the probes of the LightProbeGroups: there is none
        firstFile = pr["file"].get<std::string>();
        firstBytes = p.read(firstFile);
        auto set = load_probe_set(firstFile);
        REQUIRE_MESSAGE(set.ok(), set.error().message);
        REQUIRE(set->volumes.size() == 1);
        CHECK(set->volumes[0].id == "gi");
        CHECK(set->volumes[0].probe_count() == std::size_t(preview.result["probes"].get<int>()));
        CHECK(set->any());
        auto manifest = load_lightmap_manifest("scenes/main.lightmap.json");
        REQUIRE_MESSAGE(manifest.ok(), manifest.error().message);
        CHECK(manifest->probes.file == firstFile);
        CHECK(manifest->probes.count == 0);
        e.shutdown();
    }
    // Another engine, four threads, the files gone: the same bytes.
    for (const std::string& f : p.files())
        if (f.find(".lightmap") != std::string::npos) stdfs::remove(p.dir / "scenes" / f);
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p, "4"), nullptr, &err), err);
    auto r = e.commands().call("lightmap.bake", small());
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["probes"]["file"] == firstFile);
    CHECK(p.read(firstFile) == firstBytes);
    e.shutdown();
}

TEST_CASE("lightmap.bake: a ProbeVolume with no mesh to lightmap is a bake, and its plan survives its JSON") {
    // Every mesh out of the atlases; hours, so the plan carries a scene per hour.
    const std::string scene = R"({
  "format": "factoria.scene/1",
  "entities": [
    { "id": "floor", "name": "floor", "components": { "Transform": { "position": [0, -0.1, 0], "scale": [6, 0.2, 6] }, "MeshRenderer": { "mesh": "cube", "lightmapScale": 0 } } },
    { "id": "sun", "name": "sun", "components": { "Transform": { "rotation": [-50, 30, 0] }, "Light": { "type": "directional", "intensity": 2, "mode": "baked" } } },
    { "id": "day", "name": "day", "components": { "TimeOfDay": { "sun": "sun" } } })" +
                              volume_entity(R"("minSpacing": 2, "maxSpacing": 4, "hours": [22, 12])") + "\n  ]\n}";
    TempProject p("volumeonly", scene);
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    auto plan = plan_of(e, p);
    REQUIRE_MESSAGE(plan.ok(), plan.error().message);
    REQUIRE(plan->volumes.size() == 1);
    CHECK(plan->hourScenes.size() == 2);  // one scene per hour of any volume
    const Json text = lightmap_job::plan_to_json(*plan);
    auto parsed = parse_json(text.dump(), "<plan>");
    REQUIRE_MESSAGE(parsed.ok(), parsed.error().message);
    auto back = lightmap_job::plan_from_json(*parsed);
    REQUIRE_MESSAGE(back.ok(), back.error().message);
    CHECK(lightmap_job::plan_to_json(*back).dump() == text.dump());
    auto direct = lightmap_job::execute_here(*plan, {});
    REQUIRE_MESSAGE(direct.ok(), direct.error().message);
    const std::string file = (*direct)["probes"]["file"].get<std::string>();
    auto viaJson = lightmap_job::execute_here(*back, {});
    REQUIRE_MESSAGE(viaJson.ok(), viaJson.error().message);
    CHECK((*viaJson)["probes"]["file"] == file);
    auto set = load_probe_set(file);
    REQUIRE_MESSAGE(set.ok(), set.error().message);
    REQUIRE(set->volumes.size() == 1);
    CHECK(set->volumes[0].hours == std::vector<float>{12.0f, 22.0f});
    // Noon and night differ: the sun is up at one of them.
    const ProbeVolumeData& v = set->volumes[0];
    float noon = 0, night = 0;
    for (std::size_t i = 0; i < v.probe_count(); ++i) {
        noon += v.sh[i * 2].c[0].x;
        night += v.sh[i * 2 + 1].c[0].x;
    }
    CHECK(noon > night + 0.1f);
    e.shutdown();
}

TEST_CASE("lightmap.bake: a bake that would have no lightmap and no probe is an error and writes nothing") {
    auto scene_with = [](const std::string& volume) {
        return std::string(R"({
  "format": "factoria.scene/1",
  "entities": [
    { "id": "floor", "name": "floor", "components": { "Transform": { "position": [0, -0.1, 0], "scale": [6, 0.2, 6] }, "MeshRenderer": { "mesh": "cube", "lightmapScale": 0 } } },
    { "id": "sun", "name": "sun", "components": { "Transform": { "rotation": [-50, 30, 0] }, "Light": { "type": "directional", "intensity": 2, "mode": "baked" } } })") +
               volume_entity(volume) + "\n  ]\n}";
    };
    TempProject p("volumenothing", scene_with(R"("minSpacing": 2, "maxSpacing": 4)"));
    std::string err;
    {
        Engine e;
        REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
        auto r = e.commands().call("lightmap.bake", small());
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        e.shutdown();
    }
    const std::vector<std::string> files = p.files();
    std::vector<std::string> bytes;
    for (const std::string& f : files) bytes.push_back(p.read("scenes/" + f));
    // The box is now far from everything.
    std::ofstream(p.dir / "scenes/main.scene.json", std::ios::binary) << scene_with(
        R"("minSpacing": 2, "maxSpacing": 4, "fitScene": false, "size": [4, 4, 4], "offset": [100, 0, 0])");
    bytes[std::size_t(std::find(files.begin(), files.end(), "main.scene.json") - files.begin())] =
        p.read("scenes/main.scene.json");
    Engine e;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    auto r = e.commands().call("lightmap.bake", small());
    CHECK_FALSE(r.ok);
    const std::string said = r.error.dump();
    CHECK_MESSAGE(said.find("probe volume 'gi': its box from [98.00, -2.00, -2.00] to [102.00, 2.00, 2.00]") !=
                      std::string::npos,
                  said);
    CHECK_MESSAGE(said.find("Nothing was written") != std::string::npos, said);
    REQUIRE(p.files() == files);
    for (std::size_t i = 0; i < files.size(); ++i) CHECK(p.read("scenes/" + files[i]) == bytes[i]);
    e.shutdown();
}

TEST_CASE(
    "lightmap.bake: a mesh over the unwrap's triangle limit still places a ProbeVolume's bricks and stops light") {
    // A black sheet of 354 x 354 cells, 250,632 triangles: the unwrap takes 250,000. It has no normals here, so which way
    // it faces comes from its winding, which a mirrored transform turns round: the sheet must still face up.
    std::string nodeScale = "[1, 1, 1]", entityScale = "[1, 1, 1]";
    SUBCASE("as it is") {}
    SUBCASE("mirrored by its Transform") { entityScale = "[-1, 1, 1]"; }
    SUBCASE("mirrored by the node of its glTF") { nodeScale = "[1, 1, -1]"; }
    constexpr std::uint32_t kCells = 354;
    static_assert(2u * kCells * kCells > kLightmapUvMaxTriangles);
    std::vector<float> positions;
    std::vector<std::uint32_t> indices;
    for (std::uint32_t z = 0; z <= kCells; ++z)
        for (std::uint32_t x = 0; x <= kCells; ++x)
            positions.insert(positions.end(),
                             {8.0f * float(x) / float(kCells) - 4.0f, 0.0f, 8.0f * float(z) / float(kCells) - 4.0f});
    for (std::uint32_t z = 0; z < kCells; ++z)
        for (std::uint32_t x = 0; x < kCells; ++x) {
            const std::uint32_t a = z * (kCells + 1) + x, c = a + kCells + 1;
            indices.insert(indices.end(), {a, c, c + 1, a, c + 1, a + 1});  // facing up
        }
    const std::size_t pb = positions.size() * sizeof(float), ib = indices.size() * sizeof(std::uint32_t);
    const std::string gltf = std::format(
        R"({{"asset":{{"version":"2.0"}},"scene":0,"scenes":[{{"nodes":[0]}}],"nodes":[{{"mesh":0,"scale":{}}}],)"
        R"("meshes":[{{"primitives":[{{"attributes":{{"POSITION":0}},"indices":1}}]}}],)"
        R"("buffers":[{{"uri":"sheet.bin","byteLength":{}}}],)"
        R"("bufferViews":[{{"buffer":0,"byteOffset":0,"byteLength":{}}},{{"buffer":0,"byteOffset":{},"byteLength":{}}}],)"
        R"("accessors":[{{"bufferView":0,"componentType":5126,"count":{},"type":"VEC3","min":[-4,0,-4],"max":[4,0,4]}},)"
        R"({{"bufferView":1,"componentType":5125,"count":{},"type":"SCALAR"}}]}})",
        nodeScale, pb + ib, pb, pb, ib, positions.size() / 3, indices.size());
    const std::string scene = std::string(R"({
  "format": "factoria.scene/1",
  "settings": { "ambientLight": "#808080" },
  "entities": [
    { "id": "sheet", "name": "sheet", "components": { "Transform": { "scale": )") +
                              entityScale +
                              R"( }, "MeshRenderer": { "mesh": "assets/sheet.gltf", "color": "#000000" } } })" +
                              volume_entity(R"("minSpacing": 1, "maxSpacing": 2, "skyOcclusion": false)") + "\n  ]\n}";
    TempProject p("bigsheet", scene);
    stdfs::create_directories(p.dir / "assets");
    {
        std::ofstream bin(p.dir / "assets/sheet.bin", std::ios::binary);
        bin.write(reinterpret_cast<const char*>(positions.data()), std::streamsize(pb));
        bin.write(reinterpret_cast<const char*>(indices.data()), std::streamsize(ib));
        std::ofstream(p.dir / "assets/sheet.gltf", std::ios::binary) << gltf;
    }
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
    auto preview = e.commands().call("probes.preview", Json::object());
    REQUIRE_MESSAGE(preview.ok, preview.error.dump());
    CHECK(preview.result["probes"].get<int>() > 0);
    auto r = e.commands().call("lightmap.bake", small());
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["probes"]["volumes"][0]["probes"] == preview.result["probes"]);
    REQUIRE(r.result["skipped"].size() == 1);
    CHECK_MESSAGE(r.result["skipped"][0]["reason"].get<std::string>().find("triangles") != std::string::npos,
                  r.result.dump());
    auto set = load_probe_set(r.result["probes"]["file"].get<std::string>());
    REQUIRE_MESSAGE(set.ok(), set.error().message);
    // The lowest valid probe over the sheet: the sky above it, the black sheet below.
    const ProbeVolumeData& v = set->volumes[0];
    float height = 1e9f, up = 0, down = 0;
    for (std::size_t i = 0; i < v.probe_count(); ++i) {
        const Vec3 at = v.position(i);
        if (!v.valid[i] || at.y <= 0.05f || at.y >= height || std::fabs(at.x) > 2 || std::fabs(at.z) > 2) continue;
        height = at.y;
        up = sh_irradiance(v.sh[i], {0, 1, 0}).x;
        down = sh_irradiance(v.sh[i], {0, -1, 0}).x;
    }
    REQUIRE(height < 1.0f);
    CHECK(up > 0.05f);
    CHECK(down < 0.3f * up);
    e.shutdown();
}

TEST_CASE("lightmap.bake and probes.preview: a ProbeVolume with a mistake is refused with its field and a hint") {
    const std::pair<const char*, const char*> cases[] = {
        {R"("hours": [12])", "/ProbeVolume/hours needs a day"},
        {R"("hours": [25])", "/ProbeVolume/hours/0"},
        {R"("maxSpacing": 3)", "maxSpacing"},
        {R"("showTags": 4)", "/ProbeVolume/showTags"},
    };
    for (const auto& [fields, expected] : cases) {
        CAPTURE(fields);
        TempProject p("volumebad", scene_text(volume_entity(fields)));
        Engine e;
        std::string err;
        REQUIRE_MESSAGE(e.init(cfg(p), nullptr, &err), err);
        for (const char* command : {"probes.preview", "lightmap.bake"}) {
            auto r = e.commands().call(command, std::string(command) == "lightmap.bake" ? small() : Json::object());
            CHECK_FALSE(r.ok);
            CHECK_MESSAGE(r.error.dump().find(expected) != std::string::npos, r.error.dump());
        }
        CHECK(p.files().size() == 2);
        e.shutdown();
    }
    TempProject none("volumenone");
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(cfg(none), nullptr, &err), err);
    auto r = e.commands().call("probes.preview", Json::object());
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    CHECK(r.result["volumes"].empty());
    CHECK(r.result["probes"] == 0);
    CHECK_FALSE(e.commands().call("probes.preview", Json::object({{"volume", "gi"}})).ok);
    e.shutdown();
}
