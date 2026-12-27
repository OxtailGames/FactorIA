// Another point of view than the game's (fa/render/view_camera.h): what is drawn and what is asked about the picture follow it,
// while every question of the game (queries, Interactable, parallax, the world's state) keeps the answer of the game's camera.
// Real engine, real renderer (the headless GPU).
#include <doctest.h>

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <filesystem>
#include <fstream>
#include <optional>
#include <string>
#include <vector>

#include "fa/core/fs.h"
#include "fa/core/image.h"
#include "fa/runtime/engine.h"
#include "fa/scene/components.h"
#include "fa/scene/state_hash.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

const char* kProject = R"({
  "format": "factoria.project/1",
  "name": "View Camera Test",
  "id": "com.example.viewcamera",
  "mainScene": "scenes/main.scene.json",
  "display": { "width": 320, "height": 180 },
  "physics": { "fixedHz": 60, "pixelsPerMeter": 100 }
})";

// The camera is at (40, 0), one world unit per design pixel. "far" is a parallax layer (factor 0.5: the camera at x = 40 shifts
// it by 20), "btn" a toggle, "hud" a screen-space square in the top-left corner.
const char* kScene2D = R"({
  "format": "factoria.scene/1",
  "entities": [
    { "id": "cam", "components": { "Transform": { "position": [40, 0, 0] }, "Camera": { "clearColor": "#000000" } } },
    { "id": "far", "components": { "Transform": { "position": [260, 40, 0] }, "Shape2D": { "size": [20, 20], "color": "#20c040" },
                                   "Parallax": { "factor": [0.5, 0.5] } } },
    { "id": "btn", "components": { "Transform": { "position": [20, -30, 0] }, "Shape2D": { "size": [40, 20], "color": "#e02020" },
                                   "Interactable": { "kind": "toggle" } } },
    { "id": "hud", "components": { "Transform": { "position": [20, 20, 0] },
                                   "Shape2D": { "size": [20, 20], "color": "#ffffff", "space": "screen" } } }
  ]
})";

// A 3D scene: a perspective camera looking down -Z at a cube at the origin.
const char* kScene3D = R"({
  "format": "factoria.scene/1",
  "entities": [
    { "id": "cam", "components": { "Transform": { "position": [0, 0, 10] },
                                   "Camera": { "projection": "perspective", "clearColor": "#000000" } } },
    { "id": "cube", "components": { "Transform": { "position": [0, 0, 0] }, "MeshRenderer": { "mesh": "cube", "unlit": true } } }
  ]
})";

struct Rig {
    stdfs::path dir;
    Engine e;
    explicit Rig(const char* scene = kScene2D) {
        dir = fs::make_temp_dir("fa_view_camera").value();
        stdfs::create_directories(dir / "scenes");
        std::ofstream(dir / "factoria.json", std::ios::binary) << kProject;
        std::ofstream(dir / "scenes/main.scene.json", std::ios::binary) << scene;
        EngineConfig c;
        c.projectDir = dir.generic_string();
        c.headless = true;
        c.hotReload = false;
        std::string err;
        REQUIRE_MESSAGE(e.init(c, nullptr, &err), err);
        REQUIRE(e.renderer());
        e.step(2);
    }
    ~Rig() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    Renderer& r() { return *e.renderer(); }
    Entity id(const char* name) { return e.world().find(name); }
    Image shot() {
        Image img;
        std::string err;
        REQUIRE_MESSAGE(e.capture_scaled(img, 1.0, &err), err);
        return img;
    }
    Image shot_from(const ViewCamera& v) {
        e.set_capture_view(v);
        const Image img = shot();
        e.set_capture_view(std::nullopt);
        return img;
    }
    void click(Vec2 p) {
        for (const bool down : {true, false}) {
            e.commands().call("game.input",
                              Json{{"mouse", Json{{"position", Json::array({p.x, p.y})}, {"left", down}}}});
            e.step(1);
        }
    }
};

// A front view of the 2D scene centred on `centre`, one unit per design pixel.
ViewCamera front(Vec2 centre) {
    ViewCamera v;
    v.position = DVec3{centre.x, centre.y, 500.0};
    v.halfHeight = 90.0f;
    v.farPlane = 2000.0f;
    return v;
}

// A command that has to succeed: its result.
Json call(Engine& e, const Json& args) {
    const CommandResult out = e.commands().call("game.screenshot", args);
    REQUIRE_MESSAGE(out.ok, out.error.dump());
    return out.result;
}

std::vector<int> pixel(const Image& img, int x, int y) {
    REQUIRE(img.width == 320);
    REQUIRE(img.height == 180);
    const std::uint8_t* p = img.rgba.data() + (std::size_t(y) * 320 + std::size_t(x)) * 4;
    return {p[0], p[1], p[2]};
}
bool green(const std::vector<int>& c) { return c[1] > 120 && c[0] < 100; }
bool red(const std::vector<int>& c) { return c[0] > 150 && c[1] < 80; }
bool white(const std::vector<int>& c) { return c[0] > 200 && c[1] > 200 && c[2] > 200; }

}  // namespace

TEST_CASE("view camera: the picture's questions follow the view, the game's questions do not") {
    Rig r;
    World& w = r.e.world();
    const Vec3 p{20, -30, 0};
    const Vec2 gameScreen = r.r().world_to_screen(p);
    Vec3 gameOrigin, gameDir;
    r.r().screen_ray({10, 10}, gameOrigin, gameDir);
    CHECK(r.r().view_world_to_screen(p).x == doctest::Approx(gameScreen.x));  // no view: the same questions
    const Vec2 offset = w.get<Parallax>(r.id("far"))->offset;
    CHECK(offset.x == doctest::Approx(20.0f));

    ViewCamera v = front({140, 30});
    r.r().set_view(v);
    CHECK(r.r().has_view());
    r.e.step(1);
    CHECK(r.r().world_to_screen(p).x == doctest::Approx(gameScreen.x));
    CHECK(r.r().world_to_screen(p).y == doctest::Approx(gameScreen.y));
    Vec3 origin, dir;
    r.r().screen_ray({10, 10}, origin, dir);
    CHECK(origin.x == doctest::Approx(gameOrigin.x));
    CHECK(origin.y == doctest::Approx(gameOrigin.y));
    CHECK(r.r().cameras() == std::vector<Entity>{r.id("cam")});
    CHECK(r.r().camera_at({160, 90}) == r.id("cam"));
    CHECK(r.r().view_camera_at({160, 90}) == r.id("cam"));
    CHECK(r.r().view_geometry().position.x == doctest::Approx(140.0f));
    CHECK(r.r().view_geometry().entity == r.id("cam"));
    // (20, -30) seen from (140, 30) with one unit per pixel: 120 px left of the centre and 60 below it.
    CHECK(r.r().view_world_to_screen(p).x == doctest::Approx(40.0f));
    CHECK(r.r().view_world_to_screen(p).y == doctest::Approx(150.0f));
    CHECK(r.r().view_screen_to_world({160, 90}).x == doctest::Approx(140.0f));
    CHECK(r.r().view_screen_to_world({160, 90}).y == doctest::Approx(30.0f));
    // The parallax layer stays where the game's camera puts it: in the world, and in the picture of the view.
    CHECK(w.get<Parallax>(r.id("far"))->offset.x == doctest::Approx(offset.x));
    CHECK(green(pixel(r.shot_from(v), 160 + (280 - 140), 90 - (40 - 30))));

    r.r().set_view(std::nullopt);
    r.e.step(1);
    CHECK_FALSE(r.r().has_view());
    CHECK(r.r().view_world_to_screen(p).x == doctest::Approx(gameScreen.x));
}

TEST_CASE("view camera: a capture draws the game's camera while the editor's view is set, and leaves the view alone") {
    Rig r;
    const Image game = r.shot();
    CHECK(red(pixel(game, 140, 120)));  // the toggle, seen from the game's camera
    const ViewCamera v = front({140, 30});
    r.r().set_view(v);
    r.e.step(1);
    const Vec2 seen = r.r().view_world_to_screen({20, -30, 0});
    CHECK(r.shot().rgba == game.rgba);
    CHECK(r.r().has_view());
    CHECK(r.r().view_world_to_screen({20, -30, 0}).x == doctest::Approx(seen.x));

    const Image other = r.shot_from(front({20, -30}));
    CHECK(red(pixel(other, 160, 90)));
    CHECK(other.rgba != game.rgba);
    CHECK(r.shot_from(front({20, -30})).rgba == other.rgba);
    CHECK(r.r().view_world_to_screen({20, -30, 0}).x == doctest::Approx(seen.x));  // still the editor's
    CHECK(r.shot().rgba == game.rgba);
    r.r().set_view(std::nullopt);
    CHECK(r.shot().rgba == game.rgba);
}

TEST_CASE("view camera: the screen-space items are drawn flat over the view, or left out") {
    Rig r;
    ViewCamera v = front({2000, 0});  // nothing of the world there
    CHECK(white(pixel(r.shot_from(v), 20, 20)));
    v.hud = false;
    CHECK(pixel(r.shot_from(v), 20, 20) == std::vector<int>{0, 0, 0});
    CHECK(white(pixel(r.shot(), 20, 20)));  // the game's picture keeps its HUD
}

TEST_CASE("view camera: the game's state is the same with and without it, pointer included") {
    std::uint64_t hashes[2] = {0, 0};
    for (int run = 0; run < 2; ++run) {
        Rig r;
        const Vec2 button = r.r().world_to_screen({20, -30, 0});
        if (run == 1) r.r().set_view(front({140, 30}));
        r.e.step(3);
        r.click(button);
        if (run == 1) (void)r.shot_from(front({-500, 0}));
        r.e.step(10);
        CHECK(r.e.world().get<Interactable>(r.id("btn"))->on);
        CHECK(r.e.world().get<Parallax>(r.id("far"))->offset.x == doctest::Approx(20.0f));
        hashes[run] = world_state_hash(r.e.world()).hash;
    }
    CHECK(hashes[0] == hashes[1]);
}

TEST_CASE("view camera: a floating-origin rebase does not move the view") {
    Rig r;
    World& w = r.e.world();
    const DVec3 there = w.to_absolute({20, -30, 0});
    r.r().set_view(front({140, 30}));
    r.e.step(1);
    const Vec2 before = r.r().view_world_to_screen(w.to_local(there));
    w.rebase({1024, 0, 0});
    r.e.step(1);
    CHECK(w.to_local(there).x == doctest::Approx(20.0f - 1024.0f));
    CHECK(r.r().view_world_to_screen(w.to_local(there)).x == doctest::Approx(before.x));
    CHECK(r.r().view_world_to_screen(w.to_local(there)).y == doctest::Approx(before.y));
}

TEST_CASE("view camera: rays of a perspective view and of a top view of a 3D scene") {
    Rig r(kScene3D);
    ViewCamera v;
    v.orthographic = false;
    v.position = DVec3{10, 0, 0};
    v.rotation = Quat::from_euler_deg({0, 90, 0});  // looking down -X
    r.r().set_view(v);
    r.e.step(1);
    const Vec3 corner{0, 0.4f, 0.4f};
    const Vec2 at = r.r().view_world_to_screen(corner);
    Vec3 origin, dir;
    r.r().view_screen_ray(at, origin, dir);
    CHECK(origin.x == doctest::Approx(10.0f));
    CHECK(length(cross(corner - origin, dir)) < 0.01f);
    CHECK(r.r().view_in_front(corner));
    CHECK_FALSE(r.r().view_in_front({20, 0, 0}));
    CHECK(r.r().world_to_screen({0, 0, 0}).x == doctest::Approx(160.0f));  // the game's camera looks along -Z still

    v.orthographic = true;
    v.position = DVec3{0, 50, 0};
    v.rotation = Quat::from_euler_deg({-90, 0, 0});  // from the top
    v.halfHeight = 9.0f;
    ++v.cut;
    r.r().set_view(v);
    r.e.step(1);
    r.r().view_screen_ray({160, 90}, origin, dir);
    CHECK(dir.y == doctest::Approx(-1.0f));
    CHECK(origin.x == doctest::Approx(0.0f));
    CHECK(std::fabs(origin.z) < 0.01f);
    CHECK_FALSE(r.r().view_geometry().perspective);
    const Image top = r.shot_from(v);
    CHECK(pixel(top, 160, 90) != std::vector<int>{0, 0, 0});  // the cube, from above
    CHECK(pixel(top, 10, 10) == std::vector<int>{0, 0, 0});
}

TEST_CASE("view camera: a scene with no camera can still be looked at") {
    Rig r(R"({ "format": "factoria.scene/1", "entities": [
        { "id": "box", "components": { "Shape2D": { "size": [40, 20], "color": "#e02020" } } } ] })");
    const ViewCamera v = front({100, 0});
    r.r().set_view(v);
    r.e.step(1);
    CHECK(r.r().cameras().empty());
    CHECK(r.r().view_camera_at({160, 90}).is_null());
    CHECK(r.r().view_world_to_screen({0, 0, 0}).x == doctest::Approx(60.0f));
    CHECK(red(pixel(r.shot_from(v), 60, 90)));
}

TEST_CASE("game.screenshot view: the picture is taken from there and nothing of the game moves") {
    Rig r;
    World& w = r.e.world();
    const std::uint64_t hash = world_state_hash(w).hash;
    const Image game = r.shot();
    const Vec2 gameAt = r.r().world_to_screen({20, -30, 0});

    // The red button at (20, -30), one world unit per pixel: from the game camera at x = 40 it is left of the centre, in a
    // view centred on it it is in the middle.
    const Json out = call(
        r.e, Json{{"path", "shots/from.png"}, {"view", Json{{"center", Json::array({20, -30})}, {"height", 180}}}});
    CHECK(out["width"].get<int>() == 320);
    const auto seen = load_image((r.dir / "shots/from.png").generic_string());
    REQUIRE(seen.ok());
    CHECK(red(pixel(*seen, 160, 90)));
    CHECK_FALSE(red(pixel(game, 160, 90)));
    CHECK_FALSE(white(pixel(*seen, 20, 20)));  // the HUD is left out
    CHECK(white(pixel(game, 20, 20)));

    call(r.e, Json{{"path", "shots/hud.png"},
                   {"view", Json{{"center", Json::array({20, -30})}, {"height", 180}, {"hud", true}}}});
    const auto withHud = load_image((r.dir / "shots/hud.png").generic_string());
    REQUIRE(withHud.ok());
    CHECK(white(pixel(*withHud, 20, 20)));

    CHECK(world_state_hash(w).hash == hash);
    CHECK(r.r().world_to_screen({20, -30, 0}).x == doctest::Approx(gameAt.x));
    CHECK_FALSE(r.r().has_view());
    CHECK(r.shot().rgba == game.rgba);  // the next picture is the game's again

    // A filmstrip uses the view for every tile and leaves the game as many frames further as without it.
    const std::uint64_t frame = r.e.frame_index();
    const Json sheet = call(
        r.e,
        Json{{"frames", 4}, {"everyFrames", 2}, {"view", Json{{"center", Json::array({20, -30})}, {"height", 180}}}});
    CHECK(sheet["tiles"].size() == 3);
    CHECK(r.e.frame_index() == frame + 4);
    CHECK(r.shot().rgba == game.rgba);
}

TEST_CASE("game.screenshot view: a 3D scene from another side, and the errors name the place") {
    Rig r(kScene3D);
    const std::uint64_t hash = world_state_hash(r.e.world()).hash;
    call(r.e, Json{{"path", "shots/side.png"},
                   {"view", Json{{"from", Json::array({5, 0, 0})}, {"to", Json::array({0, 0, 0})}, {"fov", 40}}}});
    const auto side = load_image((r.dir / "shots/side.png").generic_string());
    REQUIRE(side.ok());
    CHECK(white(pixel(*side, 160, 90)));       // the unlit cube is in the middle
    CHECK_FALSE(white(pixel(*side, 10, 10)));  // and the sky around it
    // Straight down has no yaw and must still draw.
    call(r.e, Json{{"path", "shots/top.png"},
                   {"view", Json{{"from", Json::array({0, 5, 0})}, {"to", Json::array({0, 0, 0})}}}});
    const auto top = load_image((r.dir / "shots/top.png").generic_string());
    REQUIRE(top.ok());
    CHECK(white(pixel(*top, 160, 90)));
    CHECK(world_state_hash(r.e.world()).hash == hash);

    auto refused = [&](const Json& args, const char* pointer) {
        const CommandResult out = r.e.commands().call("game.screenshot", args);
        CHECK_MESSAGE(!out.ok, args.dump());
        const std::string what = out.error.dump();
        CHECK_MESSAGE(what.find(std::string("at ") + pointer + ")") != std::string::npos, what);
    };
    const Json from = Json::array({0, 0, 5}), to = Json::array({0, 0, 0});
    // The schema refuses a view that is not an object before the command sees it.
    const CommandResult text = r.e.commands().call("game.screenshot", Json{{"view", "top"}});
    CHECK_FALSE(text.ok);
    CHECK(text.error.dump().find("/view: expected object") != std::string::npos);
    refused(Json{{"view", Json{{"form", from}, {"to", to}}}}, "/view/form");
    refused(Json{{"view", Json{{"from", from}}}}, "/view");
    refused(Json{{"view", Json{{"from", from}, {"to", to}, {"height", 3}}}}, "/view");
    refused(Json{{"view", Json{{"from", Json::array({1, 2})}, {"to", to}}}}, "/view/from");
    refused(Json{{"view", Json{{"from", from}, {"to", from}}}}, "/view/to");
    refused(Json{{"view", Json{{"from", from}, {"to", to}, {"fov", 1e300}}}}, "/view/fov");
    refused(Json{{"view", Json{{"center", Json::array({0, 0})}, {"height", 0}}}}, "/view/height");
    refused(Json{{"view", Json{{"from", Json::array({1e300, 0, 0})}, {"to", to}}}}, "/view/from");
    refused(Json{{"forceTouch", true}, {"view", Json{{"from", from}, {"to", to}}}}, "/forceTouch");
    refused(Json{{"eye", "both"}, {"view", Json{{"from", from}, {"to", to}}}}, "/view");
}

TEST_CASE("game.screenshot view: a script that captures the frame between the tiles of a filmstrip gets one") {
    Rig r;
    stdfs::create_directories(r.dir / "scripts");
    std::ofstream(r.dir / "scripts/shooter.js", std::ios::binary) << R"(import { Behaviour, render } from 'factoria';
export default class Shooter extends Behaviour {
  onUpdate() {
    let at = 1;
    try { render.captureTexture({ width: 32, height: 18 }).destroy(); } catch (e) { at = 2; }
    this.entity.get('Transform').position = [at, 0, 0];
  }
})";
    const Entity shooter = r.e.world().create("shooter");
    for (const auto& [component, fields] :
         {std::pair<const char*, Json>{"Transform", Json::object()},
          std::pair<const char*, Json>{"Script", Json{{"path", "scripts/shooter.js"}}}}) {
        const CommandResult added = r.e.commands().call(
            "scene.set_component", Json{{"id", "shooter"}, {"component", component}, {"fields", fields}});
        REQUIRE_MESSAGE(added.ok, added.error.dump());
    }
    call(r.e, Json{{"frames", 2}, {"view", Json{{"center", Json::array({20, -30})}, {"height", 180}}}});
    CHECK(r.e.world().get<Transform>(shooter)->position.x == 1.0f);
}

TEST_CASE("render.pathtrace: draws the game's camera while the editor's view is set, where a device traces rays") {
    Rig r(kScene3D);
    if (!r.e.ray_tracing_status().value("supported", false)) {
        MESSAGE("skipped: this machine's device cannot trace rays");
        return;
    }
    auto picture = [&](const char* name) {
        const std::string file = (r.dir / name).generic_string();
        const CommandResult out = r.e.commands().call("render.pathtrace", Json{{"samples", 4}, {"path", file}});
        REQUIRE_MESSAGE(out.ok, out.error.dump());
        const auto img = load_image(file);
        REQUIRE(img.ok());
        return img->rgba;
    };
    const auto game = picture("game.png");
    ViewCamera v;  // from the side of the cube, far enough to leave it small
    v.position = DVec3{0.0, 0.0, 500.0};
    v.halfHeight = 90.0f;
    v.farPlane = 2000.0f;
    r.r().set_view(v);
    CHECK(picture("held.png") == game);
    CHECK(r.r().has_view());  // and the editor's view is still there
}
