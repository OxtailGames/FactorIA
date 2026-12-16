// Footprints (docs/outdoors/OUTDOORS_WEATHER.md, "Footprints") through the whole engine: marks only in snow or mud, placed every stride on the ground
// and turned to it, alternating, capped, faded by time and snowfall, never saved, removed with their cause, in 2D as sprites.
#include <doctest.h>

#include <cmath>
#include <filesystem>
#include <fstream>

#include "fa/core/fs.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/footprints.h"
#include "fa/scene/components.h"
#include "fa/scene/footprints.h"
#include "fa/scene/serialize.h"
#include "fa/scene/weather.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

const char* kProject = R"({
  "format": "factoria.project/1", "name": "Footprints Test", "id": "com.example.footprints", "mainScene": "scenes/main.scene.json",
  "display": { "width": 320, "height": 180, "scaleMode": "pixelPerfect" }, "physics": { "fixedHz": 60, "pixelsPerMeter": 100 }
})";

// A static ground, its top at y = 0, over x and z in [-40, 40] (a slope next to it, a wall nowhere); a hero standing on it.
// Weather rises are fast, so the ground is snowy or wet in a step.
std::string scene3d(const std::string& weather, const std::string& footprints, const std::string& extra = "",
                    const std::string& heroChildren = "") {
    return R"({
  "format": "factoria.scene/1",
  "settings": { "gravity3D": [0, 0, 0] },
  "entities": [
    { "id": "cam", "components": { "Transform": { "position": [0, 6, 10] }, "Camera": { "projection": "perspective" } } },
    { "id": "sky", "components": { "Weather": { "state": ")" +
           weather + R"(", "transition": 0, "snowRise": 10, "wetnessRise": 10, "precipitationParticles": false } } },
    { "id": "ground", "components": { "Transform": { "position": [0, -0.5, 0] }, "RigidBody3D": { "type": "static" },
                                      "Collider3D": { "shape": "box", "size": [80, 1, 80] } } },
    { "id": "hero", "components": { "Transform": { "position": [0, 0, 0] }, "Footprints": )" +
           footprints + R"( })" + heroChildren + R"( })" + extra + R"(
  ]
})";
}

std::string scene2d(const std::string& weather) {
    return R"({
  "format": "factoria.scene/1",
  "entities": [
    { "id": "cam", "components": { "Transform": { "position": [0, 0, 0] }, "Camera": { "projection": "orthographic" } } },
    { "id": "sky", "components": { "Weather": { "state": ")" +
           weather + R"(", "transition": 0, "snowRise": 10, "wetnessRise": 10, "precipitationParticles": false } } },
    { "id": "hero", "components": { "Transform": { "position": [0, 0, 0] }, "Sprite": { "layer": 3 },
                                    "Footprints": { "stride": 1.0, "spacing": 0.4, "size": 0.5 } } }
  ]
})";
}

struct TempProject {
    stdfs::path dir;
    explicit TempProject(const std::string& scene) {
        dir = fs::make_temp_dir("fa_footprints_test").value();
        put("factoria.json", kProject);
        put("scenes/main.scene.json", scene);
    }
    ~TempProject() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    void put(const std::string& rel, const std::string& text) const {
        stdfs::create_directories((dir / rel).parent_path());
        std::ofstream(dir / rel, std::ios::binary) << text;
    }
    EngineConfig config() const {
        EngineConfig c;
        c.projectDir = dir.generic_string();
        c.headless = true;
        c.hotReload = false;
        return c;
    }
};

// A scene, an engine and the hero that walks.
struct Rig {
    TempProject p;
    Engine e;
    Entity hero;
    explicit Rig(const std::string& scene) : p(scene) {
        std::string err;
        REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
        hero = e.world().find_by_id("hero");
        REQUIRE(e.world().alive(hero));
        e.step(2);  // the weather settles; the hero's first position is taken
    }
    void walk_to(double x, double y, double z) {
        e.world().set_world_position(hero, Vec3{float(x), float(y), float(z)});
        e.step(1);
    }
    // Walks along +x in steps of one metre.
    void walk_x(int metres) {
        const double x0 = e.world().world_matrix(hero).translation().x;
        for (int i = 1; i <= metres; ++i) walk_to(x0 + i, 0, e.world().world_matrix(hero).translation().z);
    }
    Json list(const char* entity = "hero") {
        auto r = e.commands().call("footprints.list", Json{{"entity", entity}});
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        return r.result;
    }
    std::size_t decals() { return e.world().entities_with<Decal>().size(); }
};

}  // namespace

TEST_CASE("footprints: marks only in snow or mud, only after a stride, on the ground, alternating") {
    Rig r(scene3d("snow", R"({ "stride": 1.0, "spacing": 0.4, "size": 0.3 })"));
    CHECK(r.list()["ground"] == "snow");
    r.walk_to(0.5, 0, 0);  // half a stride: nothing yet
    CHECK(r.decals() == 0);
    r.walk_to(1.0, 0, 0);
    CHECK(r.decals() == 1);
    r.walk_x(3);
    Json l = r.list();
    REQUIRE(l["count"] == 4);
    const Json& marks = l["entities"][0]["marks"];
    // The first mark is the right foot (z = +0.2 when walking along +x), then the left, and so on; all on the ground (y = 0).
    CHECK(marks[0]["z"].get<double>() == doctest::Approx(0.2));
    CHECK(marks[1]["z"].get<double>() == doctest::Approx(-0.2));
    CHECK(marks[2]["z"].get<double>() == doctest::Approx(0.2));
    CHECK(marks[3]["z"].get<double>() == doctest::Approx(-0.2));
    for (int i = 0; i < 4; ++i) {
        CHECK(marks[i]["y"].get<double>() == doctest::Approx(0.0).epsilon(0.01));
        CHECK(marks[i]["x"].get<double>() == doctest::Approx(1.0 + i));
        CHECK(marks[i]["kind"] == "snow");
    }
    // A mark lies flat: its local +Z is the normal of the ground, and it is hidden and never saved.
    World& w = r.e.world();
    const Entity m = w.entities_with<Decal>().front();
    const Vec3 up = normalize(w.world_matrix(m).transform_dir(Vec3{0, 0, 1}));
    CHECK(up.y == doctest::Approx(1.0f).epsilon(0.001));
    CHECK(w.info(m).streamedProxy);
    CHECK(save_scene(w)["entities"].size() == 4);  // cam, sky, ground, hero
    const Decal* d = w.get<Decal>(m);
    CHECK(d->color.b > d->color.r);  // the blue-grey of a snow print
}

TEST_CASE("footprints: a dry scene, no Weather and no ground leave nothing; wet ground leaves mud prints") {
    {
        Rig r(scene3d("clear", R"({ "stride": 1.0 })"));
        r.walk_x(4);
        CHECK(r.decals() == 0);
        CHECK(r.list()["ground"] == "dry");
        CHECK(r.list()["entities"][0]["reason"] == "dry ground");
    }
    {  // no Weather at all: no marks, no state
        std::string s = scene3d("clear", R"({ "stride": 1.0 })");
        Rig r(s);
        r.e.world().destroy(r.e.world().find_by_id("sky"));
        r.e.step(2);
        r.walk_x(4);
        CHECK(r.decals() == 0);
        CHECK(r.list()["weather"] == false);
        CHECK(r.list()["entities"][0]["reason"] == "no Weather");  // listed, with no marks
        CHECK(r.list()["entities"][0]["count"] == 0);
        CHECK(r.list()["total"] == 0);
    }
    {  // no ground below the hero: nothing, and the stride is spent
        Rig r(scene3d("snow", R"({ "stride": 1.0 })"));
        r.walk_to(100, 0, 0);  // a teleport
        for (int i = 1; i <= 4; ++i) r.walk_to(100 + i, 0, 0);
        CHECK(r.decals() == 0);
        CHECK(r.list()["entities"][0]["reason"] == "no ground");
        r.walk_to(100, 0, 0);
        r.walk_to(0, 0, 0);  // back over the ground: teleport, then walk
        r.walk_x(2);
        CHECK(r.decals() == 2);
    }
    {  // rain: wet, no snow
        Rig r(scene3d("rain", R"({ "stride": 1.0 })"));
        r.walk_x(2);
        Json l = r.list();
        CHECK(l["ground"] == "mud");
        REQUIRE(l["count"] == 2);
        CHECK(l["entities"][0]["marks"][0]["kind"] == "mud");
        const Decal* d = r.e.world().get<Decal>(r.e.world().entities_with<Decal>().front());
        CHECK(d->color.r < 0.2f);  // dark
    }
    {  // a ground that is only a little snowy is under the threshold
        Rig r(
            scene3d("rain", R"({ "stride": 1.0, "minSnow": 0.5, "minWetness": 0.95 })"));  // wetness 0.9 is not enough
        r.walk_x(3);
        CHECK(r.decals() == 0);
    }
}

TEST_CASE("footprints: tracks, maxMarks reuses the oldest, the global cap") {
    {
        Rig r(scene3d("snow", R"({ "stride": 1.0, "spacing": 1.0, "mode": "tracks", "maxMarks": 6 })"));
        r.walk_x(2);
        CHECK(r.decals() == 4);  // two tracks a stride
        Json marks = r.list()["entities"][0]["marks"];
        CHECK(marks[0]["z"].get<double>() == doctest::Approx(0.5));
        CHECK(marks[1]["z"].get<double>() == doctest::Approx(-0.5));
        CHECK(marks[0]["x"].get<double>() ==
              doctest::Approx(0.5));  // the segment just travelled: centred half a stride back
    }
    {
        Rig r(scene3d("snow", R"({ "stride": 1.0, "maxMarks": 3 })"));
        r.walk_x(7);
        Json l = r.list();
        REQUIRE(l["count"] == 3);
        CHECK(l["entities"][0]["marks"][0]["x"].get<double>() == doctest::Approx(5.0));  // the oldest were reused
        CHECK(l["entities"][0]["marks"][2]["x"].get<double>() == doctest::Approx(7.0));
        r.e.step(1);
        CHECK(r.decals() == 3);  // the reused ones are gone from the world too
    }
    {  // a stride shorter than a step's travel makes at most kFootprintMaxPerStep marks a step
        Rig r(scene3d("snow", R"({ "stride": 0.05, "maxMarks": 256 })"));
        r.walk_to(10, 0, 0);
        CHECK(r.decals() == kFootprintMaxPerStep);
    }
}

TEST_CASE("footprints: marks fade with time and with snowfall, and are removed") {
    {
        Rig r(scene3d("rain", R"({ "stride": 1.0, "lifetime": 2.0 })"));
        r.walk_x(1);
        REQUIRE(r.decals() == 1);
        const Entity m = r.e.world().entities_with<Decal>().front();
        r.e.step(30);  // 0.5 s: solid
        CHECK(r.e.world().get<Decal>(m)->opacity == doctest::Approx(0.85f));
        r.e.step(60);  // 1.5 s: fading
        const float o = r.e.world().get<Decal>(m)->opacity;
        CHECK(o < 0.5f);
        CHECK(o > 0.0f);
        r.e.step(60);  // past its lifetime
        r.e.step(1);
        CHECK(r.decals() == 0);
        CHECK(r.list()["count"] == 0);
    }
    {  // lifetime 0 never fades by time (rain does not bury); snow does
        Rig r(scene3d("rain", R"({ "stride": 1.0, "lifetime": 0 })"));
        r.walk_x(1);
        r.e.step(1200);
        CHECK(r.decals() == 1);
        CHECK(r.e.world().get<Decal>(r.e.world().entities_with<Decal>().front())->opacity == doctest::Approx(0.85f));
    }
    {
        Rig r(scene3d("snow", R"({ "stride": 1.0, "lifetime": 0 })"));
        REQUIRE(weather_output(r.e.world()).precipitation >
                0.5f);  // the built-in snow: 0.6 a step, so it takes 100 s to bury
        r.walk_x(1);
        REQUIRE(r.decals() == 1);
        r.e.step(4500);  // 75 s of snowfall
        REQUIRE(r.decals() == 1);
        CHECK(r.e.world().get<Decal>(r.e.world().entities_with<Decal>().front())->opacity < 0.7f);
        r.e.step(2000);  // 108 s: buried
        r.e.step(1);
        CHECK(r.decals() == 0);
    }
}

TEST_CASE("footprints: removing the component, the Weather, disabling it or reloading the scene clears the marks") {
    const std::string scene = scene3d("snow", R"({ "stride": 1.0 })");
    {
        Rig r(scene);
        r.walk_x(3);
        REQUIRE(r.decals() == 3);
        r.e.world().remove<Footprints>(r.hero);
        r.e.step(2);
        CHECK(r.decals() == 0);
    }
    {
        Rig r(scene);
        r.walk_x(3);
        r.e.world().destroy(r.e.world().find_by_id("sky"));
        r.e.step(2);
        CHECK(r.decals() == 0);
        CHECK(r.list()["total"] == 0);
    }
    {
        Rig r(scene);
        r.walk_x(3);
        r.e.world().get<Footprints>(r.hero)->enabled = false;
        r.e.step(2);
        CHECK(r.decals() == 0);
        CHECK(r.list()["entities"][0]["reason"] == "disabled");
    }
    {
        Rig r(scene);
        r.walk_x(3);
        REQUIRE(r.decals() == 3);
        r.e.reload_scene();
        r.e.step(2);
        CHECK(r.decals() == 0);
        r.hero = r.e.world().find_by_id("hero");
        r.e.step(2);
        r.walk_x(2);
        CHECK(r.decals() == 2);
    }
}

TEST_CASE("footprints: the 2D form places sprites one layer under the entity") {
    Rig r(scene2d("snow"));
    r.walk_to(0, 0.5 * 100, 0);  // pixelsPerMeter 100: stride 1 m = 100 units; half a stride
    CHECK(r.e.world().entities_with<Sprite>().size() == 1);  // only the hero's
    r.walk_to(0, 100, 0);
    const auto sprites = r.e.world().entities_with<Sprite>();
    REQUIRE(sprites.size() == 2);
    const Entity mark = sprites[1] == r.hero ? sprites[0] : sprites[1];
    const Sprite* s = r.e.world().get<Sprite>(mark);
    CHECK(s->layer == 2);
    CHECK(s->size.x == doctest::Approx(50.0f));
    CHECK(s->size.y == doctest::Approx(100.0f));
    CHECK(r.e.world().info(mark).streamedProxy);
    const Vec3 p = r.e.world().world_matrix(mark).translation();
    CHECK(p.y == doctest::Approx(100.0f));
    CHECK(std::fabs(p.x) == doctest::Approx(20.0f));  // spacing 0.4 m: 20 units to each side
    CHECK(save_scene(r.e.world())["entities"].size() == 3);
    CHECK(r.decals() == 0);
}

TEST_CASE("footprints: the same steps give the same marks") {
    const std::string scene = scene3d("snow", R"({ "stride": 0.8, "spacing": 0.3 })");
    Json a, b;
    for (Json* out : {&a, &b}) {
        Rig r(scene);
        for (int i = 1; i <= 12; ++i) r.walk_to(0.45 * i, 0, 0.1 * std::sin(i));
        *out = r.list();
    }
    CHECK(a.dump() == b.dump());
    CHECK(a["count"].get<int>() > 5);
}

TEST_CASE("footprints: the built-in pictures and the command's schema") {
    for (int shape = 0; shape < 2; ++shape) {
        const Image img = footprint_image(shape);
        REQUIRE(img.width == 32);
        REQUIRE(img.height == 64);
        int solid = 0, empty = 0;
        for (int i = 3; i < int(img.rgba.size()); i += 4) (img.rgba[std::size_t(i)] > 200 ? solid : empty)++;
        CHECK(solid > 200);
        CHECK(empty > 200);
        CHECK(footprint_image(shape).rgba == img.rgba);
    }
    TempProject p(scene3d("snow", "{}"));
    Engine e;
    std::string err;
    REQUIRE_MESSAGE(e.init(p.config(), nullptr, &err), err);
    const CommandInfo* info = e.commands().info("footprints.list");
    REQUIRE(info != nullptr);
    CHECK(info->readOnly);
    CHECK(info->description.find("Example") != std::string::npos);
    auto bad = e.commands().call("footprints.list", Json{{"entity", "nobody"}});
    CHECK_FALSE(bad.ok);
}

TEST_CASE("footprints: another character, a child collider of a moving body and the actor's own colliders are not the "
          "ground") {
    // Hovering just over the path of the hero (x = 2 and x = 3, z = 0), tops at y = 0.42 and y = 0.5, under the rays' start (y = 0.6):
    // a second capsule with a CharacterController3D and no body, and a box that is the child of a dynamic body.
    const std::string extra = R"(,
    { "id": "other", "components": { "Transform": { "position": [2, 0.2, 0] },
                                     "CharacterController3D": { "radius": 0.3, "height": 0.6 } } },
    { "id": "pod", "components": { "Transform": { "position": [3, 0.2, 0] }, "RigidBody3D": { "type": "dynamic", "gravityScale": 0 } },
      "children": [ { "id": "podShell", "components": { "Transform": {}, "Collider3D": { "shape": "box", "size": [0.8, 0.6, 0.8] } } } ] })";
    // The actor's own child: a box over its feet that the ground ray starts above (its top is at y = 0.4).
    const std::string heroChildren = R"(, "children": [ { "id": "heroShell", "components": {
        "Transform": { "position": [0, 0.3, 0.2] }, "Collider3D": { "shape": "box", "size": [0.2, 0.2, 0.2] } } } ])";
    Rig r(scene3d("snow", R"({ "stride": 1.0, "spacing": 0.4, "size": 0.3 })", extra, heroChildren));
    r.walk_to(0.0, 0, 0);
    r.walk_x(5);
    Json l = r.list();
    REQUIRE(l["count"] == 5);
    const Json& marks = l["entities"][0]["marks"];
    for (int i = 0; i < 5; ++i)
        CHECK_MESSAGE(marks[i]["y"].get<double>() == doctest::Approx(0.0).epsilon(0.01), "mark ", i);
}
