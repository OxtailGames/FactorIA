// surface() of custom materials at ray hits (docs/SHADERS.md, "`surface()` at a ray hit"), end to end: a floor whose
// checker only its surface() makes, seen in a mirror and compared with the same floor seen straight on from the mirrored
// camera; the same floor made by a material graph; a surface() that cannot run there; the limit of materials; and nothing
// at all without ray tracing. Here and not in the render tests: the materials are compiled by the tooling.
#include <doctest.h>

#include <cstdlib>
#include <filesystem>
#include <mutex>
#include <string>
#include <vector>

#include "asset_test_helpers.h"
#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/core/log.h"
#include "fa/render/renderer.h"
#include "fa/runtime/engine.h"
#include "fa/scene/components.h"
#include "fa/tooling/material_graph.h"
#include "fa/tooling/setup.h"
#include "fa/tooling/shaders.h"
#include "test_helpers.h"

using namespace fa;
using namespace fa::testing;

namespace {

constexpr int kWidth = 320, kHeight = 180;
// Floor seen in the mirror, below the horizon: between about 6 and 17 m from the mirrored camera.
constexpr int kX0 = 40, kX1 = 280, kY0 = 104, kY1 = 128;

const char* const kChecker = R"(void surface(in SurfaceInput i, inout Surface s) {
    vec2 c = floor(i.world_pos.xz * 0.5);
    s.albedo = mod(c.x + c.y, 2.0) < 0.5 ? first.rgb : second.rgb;
    s.roughness = 1.0;
    s.metallic = 0.0;
}
)";
const char* const kCheckerMaterial = R"({"format":"factoria.material/1","shader":"shaders/checker.surface.glsl",
  "params":{"first":{"type":"color","default":[0.05,0.9,0.05,1],"doc":"One square."},
            "second":{"type":"color","default":[0.05,0.05,0.9,1],"doc":"The other."}}})";
// The same checker as nodes: step(0, sin(x pi/2) sin(z pi/2)).
const char* const kGraphMaterial = R"({"format":"factoria.material/1","shader":"shaders/graph.surface.glsl","graph":{
  "nodes":[
    {"id":"p","type":"position.world","pos":[0,0]},
    {"id":"xyz","type":"math.split","pos":[0,0]},
    {"id":"x","type":"math.mul","pos":[0,0],"inputs":{"b":1.5707963}},
    {"id":"z","type":"math.mul","pos":[0,0],"inputs":{"b":1.5707963}},
    {"id":"sx","type":"math.sin","pos":[0,0]},
    {"id":"sz","type":"math.sin","pos":[0,0]},
    {"id":"both","type":"math.mul","pos":[0,0]},
    {"id":"side","type":"math.step","pos":[0,0],"inputs":{"edge":0.0}},
    {"id":"mix","type":"math.lerp","pos":[0,0],"inputs":{"a":[0.05,0.9,0.05],"b":[0.05,0.05,0.9]}},
    {"id":"out","type":"output","pos":[0,0],"inputs":{"roughness":1.0,"metallic":0.0}}],
  "links":[
    {"from":"p.position","to":"xyz.value"},
    {"from":"xyz.x","to":"x.a"},
    {"from":"xyz.z","to":"z.a"},
    {"from":"x.result","to":"sx.x"},
    {"from":"z.result","to":"sz.x"},
    {"from":"sx.result","to":"both.a"},
    {"from":"sz.result","to":"both.b"},
    {"from":"both.result","to":"side.x"},
    {"from":"side.result","to":"mix.t"},
    {"from":"mix.result","to":"out.albedo"}]}})";
// gl_FragCoord is a fragment built-in: fine on screen, nothing a ray hit has (line 2).
const char* const kScreenOnly = R"(void surface(in SurfaceInput i, inout Surface s) {
    s.albedo = vec3(step(0.0, gl_FragCoord.x), 0.0, 0.0);
    s.roughness = 1.0;
}
)";

struct MirrorProject : AssetsProject {
    std::filesystem::path previousRoot = fs::project_root();

    MirrorProject() {
        std::filesystem::create_directories(file("materials"));
        std::filesystem::create_directories(file("shaders"));
        std::filesystem::create_directories(file("scenes"));
        write_all(file("factoria.json"), R"({"format":"factoria.project/1","name":"Mirror","id":"com.example.mirror",
            "mainScene":"scenes/main.scene.json","display":{"width":320,"height":180}})");
        write_all(file("materials/checker.material.json"), kCheckerMaterial);
        write_all(file("shaders/checker.surface.glsl"), kChecker);
        write_all(file("materials/graph.material.json"), kGraphMaterial);
        write_all(file("materials/screen.material.json"),
                  R"({"format":"factoria.material/1","shader":"shaders/screen.surface.glsl"})");
        write_all(file("shaders/screen.surface.glsl"), kScreenOnly);
        write_all(file("scenes/main.scene.json"), R"({"format":"factoria.scene/1","entities":[
          {"id":"cam","components":{"Transform":{"position":[0,1.5,4]},"Camera":{"projection":"perspective","fov":55}}},
          {"id":"sun","components":{"Transform":{"rotation":[-60,0,0]},"Light":{"type":"directional"}}},
          {"id":"floor","components":{"Transform":{"scale":[80,1,80]},
              "MeshRenderer":{"mesh":"plane","roughness":1,"material":"materials/checker.material.json"}}},
          {"id":"mirror","components":{"Transform":{"position":[0,1.5,-2],"scale":[10,3,0.1]},
              "MeshRenderer":{"mesh":"cube","metallic":1,"roughness":0}}}]})");
        fs::set_project_root(dir);
        register_material_graph_commands(registry, dir);
        ok("material.graph.generate", {{"material", "materials/graph.material.json"}});
    }
    ~MirrorProject() { fs::set_project_root(previousRoot); }

    void start(Engine& engine) const {
        EngineConfig cfg;
        cfg.projectDir = dir;
        cfg.headless = true;
        cfg.hotReload = false;
        cfg.shaderCompiler = make_engine_shader_compiler(dir);
        std::string error;
        REQUIRE_MESSAGE(engine.init(cfg, nullptr, &error), error);
    }
};

Json run(Engine& engine, const std::string& command, const Json& args) {
    CommandResult r = engine.commands().call(command, args);
    REQUIRE_MESSAGE(r.ok, r.error.dump());
    return r.result;
}

Image shot(Engine& engine) {
    Image img;
    std::string error;
    for (int i = 0; i < 8; ++i)  // the first frames build the structures
        REQUIRE_MESSAGE(engine.capture_frame(img, &error), error);
    REQUIRE(img.width == kWidth);
    REQUIRE(img.height == kHeight);
    return img;
}

// Green minus blue of a pixel.
int hue(const Image& img, int x, int y) {
    const std::size_t at = (std::size_t(y) * std::size_t(img.width) + std::size_t(x)) * 4;
    return int(img.rgba[at + 1]) - int(img.rgba[at + 2]);
}

struct Seen {
    float agreement;  // of the clear pixels of the direct view, the share the mirror shows in the same colour
    float green;      // the share of green among them
};

// The mirror's pixel (x, y) shows what the mirrored camera sees at (width - 1 - x, y). `middle` splits the mirror's two
// colours: it mixes the hit with what the wall itself reflects.
Seen compare(const Image& mirror, const Image& direct) {
    double low = 0, high = 0;
    int lows = 0, highs = 0;
    for (int y = kY0; y < kY1; ++y)
        for (int x = kX0; x < kX1; ++x) {
            const int d = hue(direct, kWidth - 1 - x, y);
            if (d > 60) high += hue(mirror, x, y), ++highs;
            if (d < -60) low += hue(mirror, x, y), ++lows;
        }
    REQUIRE(highs > 500);
    REQUIRE(lows > 500);
    low /= lows;
    high /= highs;
    const double middle = (low + high) / 2;
    int same = 0;
    for (int y = kY0; y < kY1; ++y)
        for (int x = kX0; x < kX1; ++x) {
            const int d = hue(direct, kWidth - 1 - x, y);
            if (d > 60) same += hue(mirror, x, y) > middle ? 1 : 0;
            if (d < -60) same += hue(mirror, x, y) < middle ? 1 : 0;
        }
    MESSAGE("green minus blue in the mirror: green squares ", high, ", blue squares ", low);
    return {high - low > 20 ? float(same) / float(highs + lows) : 0.0f, float(highs) / float(highs + lows)};
}

struct Warnings {
    std::mutex mutex;
    std::vector<std::string> lines;
    int sink;
    Warnings() {
        sink = add_log_sink([this](const LogEntry& e) {
            std::lock_guard lock(mutex);
            if (e.level == LogLevel::Warn) lines.push_back(e.message);
        });
    }
    ~Warnings() { remove_log_sink(sink); }
    std::vector<std::string> with(const std::string& text) {
        std::lock_guard lock(mutex);
        std::vector<std::string> out;
        for (const std::string& l : lines)
            if (l.find(text) != std::string::npos) out.push_back(l);
        return out;
    }
};

void set_floor(Engine& engine, const std::string& material) {
    const Entity e = engine.world().find("floor");
    engine.world().get<MeshRenderer>(e)->material = material;
}

}  // namespace

TEST_CASE("real sokol-shdc: rt custom materials: a surface() checker seen in a mirror is the one seen straight on") {
    FA_SKIP_WITHOUT_SHDC(SetupContext{}, "sokol-shdc is not installed: skipped here, runs in CI");
    MirrorProject p;
    Engine engine;
    p.start(engine);
    REQUIRE(engine.renderer() != nullptr);
    if (!engine.renderer()->supports("raytracing") || !engine.renderer()->supports("raytracingTextures")) {
        MESSAGE("skipped: this device does not trace textured surfaces");
        return;
    }
    Warnings warnings;
    const Entity cam = engine.world().find("cam");
    const Entity mirror = engine.world().find("mirror");
    // The floor straight on, from the camera mirrored in the wall's face (z = -1.95), without the wall.
    const auto direct_view = [&] {
        engine.world().get<Transform>(cam)->position = {0, 1.5f, -7.9f};
        engine.world().get<Transform>(cam)->rotation = {0, 180, 0};
        engine.world().get<Transform>(mirror)->position = {0, 1.5f, -200};
        Image img = shot(engine);
        engine.world().get<Transform>(cam)->position = {0, 1.5f, 4};
        engine.world().get<Transform>(cam)->rotation = {0, 0, 0};
        engine.world().get<Transform>(mirror)->position = {0, 1.5f, -2};
        return img;
    };

    // Ray tracing off: nothing of this exists.
    shot(engine);
    CHECK_FALSE(run(engine, "game.render_stats", Json::object()).contains("rtCustomMaterials"));
    for (const auto& e : std::filesystem::recursive_directory_iterator(p.file(".factoria/shader-cache")))
        if (e.is_regular_file()) CHECK(read_all(e.path()).find("rtSurface") == std::string::npos);

    for (const std::string material : {"materials/checker.material.json", "materials/graph.material.json"}) {
        INFO(material);
        set_floor(engine, material);
        run(engine, "render.ray_tracing", {{"enabled", false}});
        const Image direct = direct_view();
        run(engine, "render.ray_tracing", {{"enabled", true}, {"reflections", true}, {"maxCustomMaterials", 8}});
        const Image with = shot(engine);
        const Json stats = run(engine, "game.render_stats", Json::object());
        CHECK(stats.value("rtCustomMaterials", -1) == 1);
        CHECK(stats.value("rtCustomMaterialsDropped", -1) == 0);
        CHECK(stats.value("rtCustomMaterialsFailed", -1) == 0);
        const Seen seen = compare(with, direct);
        MESSAGE("agreement ", seen.agreement, ", green share ", seen.green);
        CHECK(seen.agreement > 0.9f);
        CHECK(seen.green > 0.2f);
        CHECK(seen.green < 0.8f);
        // With none allowed the mirror has the constants: no checker to agree with.
        run(engine, "render.ray_tracing", {{"maxCustomMaterials", 0}});
        const Image without = shot(engine);
        CHECK(compare(without, direct).agreement == 0.0f);
    }
    CHECK(warnings.with("at a ray hit").empty());

    // An edit of the snippet remakes the pass: the two colours swapped, in the mirror as on screen.
    std::string swapped = kChecker;
    swapped.replace(swapped.find("first.rgb : second.rgb"), 22, "second.rgb : first.rgb");
    write_all(p.file("shaders/checker.surface.glsl"), swapped);
    engine.renderer()->reload_asset("shaders/checker.surface.glsl");
    set_floor(engine, "materials/checker.material.json");
    run(engine, "render.ray_tracing", {{"enabled", false}});
    const Image editedDirect = direct_view();
    // As in a window, whose frames compile on a job: a picture that is asked for waits for the shader all the same.
    engine.renderer()->set_shader_compile_wait(false);
    run(engine, "render.ray_tracing", {{"enabled", true}, {"reflections", true}, {"maxCustomMaterials", 8}});
    CHECK(compare(shot(engine), editedDirect).agreement > 0.9f);
    CHECK_FALSE(engine.renderer()->shader_compile_wait());
    engine.renderer()->set_shader_compile_wait(true);

    // A surface() that cannot run at a hit: its constants there, one warning with the author's file and line.
    run(engine, "render.ray_tracing", {{"maxCustomMaterials", 0}});
    set_floor(engine, "materials/screen.material.json");
    const Image constants = shot(engine);
    run(engine, "render.ray_tracing", {{"maxCustomMaterials", 8}});
    const Image refused = shot(engine);
    Json stats = run(engine, "game.render_stats", Json::object());
    CHECK(stats.value("rtCustomMaterials", -1) == 0);
    CHECK(stats.value("rtCustomMaterialsFailed", -1) == 1);
    CHECK(refused.rgba == constants.rgba);
    const std::vector<std::string> said = warnings.with("cannot run at a ray hit");
    REQUIRE(said.size() == 1);
    CHECK(said[0].find("materials/screen.material.json") != std::string::npos);
    CHECK(said[0].find("shaders/screen.surface.glsl:2") != std::string::npos);
    CHECK(said[0].find("`gl_FragCoord` does not exist at a ray hit") != std::string::npos);

    // The limit: the floor is nearer than the wall, so it is the one with a pass.
    set_floor(engine, "materials/checker.material.json");
    engine.world().get<MeshRenderer>(mirror)->material = "materials/graph.material.json";
    run(engine, "render.ray_tracing", {{"maxCustomMaterials", 1}});
    shot(engine);
    stats = run(engine, "game.render_stats", Json::object());
    CHECK(stats.value("rtCustomMaterials", -1) == 1);
    CHECK(stats.value("rtCustomMaterialsDropped", -1) == 1);
    CHECK(warnings.with("maxCustomMaterials is 1").size() == 1);
}
