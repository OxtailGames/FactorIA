#include <doctest.h>

#include <chrono>
#include <filesystem>

#include "fa/core/deprecation.h"
#include "fa/core/features.h"
#include "fa/core/fs.h"
#include "fa/core/json_schema.h"
#include "fa/core/log.h"
#include "fa/scene/postprocess.h"
#include "fa/scene/serialize.h"

using namespace fa;

namespace {
struct TempProject {
    std::filesystem::path dir, oldRoot;
    TempProject() {
        oldRoot = fs::project_root();
        dir = std::filesystem::temp_directory_path() /
              ("fa_test_scene_" + std::to_string(std::chrono::steady_clock::now().time_since_epoch().count()));
        std::filesystem::create_directories(dir);
        fs::set_project_root(dir);
    }
    ~TempProject() {
        fs::set_project_root(oldRoot);
        std::error_code ec;
        std::filesystem::remove_all(dir, ec);
    }
};

bool has_message(const LoadReport& r, LoadMessage::Severity sev, const std::string& needle) {
    for (const auto& m : r.messages)
        if (m.severity == sev && m.to_string().find(needle) != std::string::npos) return true;
    return false;
}
const auto kErr = LoadMessage::Severity::Error;
const auto kWarn = LoadMessage::Severity::Warning;

const char* kScene = R"({
  "format": "factoria.scene/1",
  "settings": { "gravity2D": [0, -500], "fogDensity": 0.25, "music": "assets/m.ogg" },
  "entities": [
    { "id": "player", "name": "Player", "tags": ["hero", "x"],
      "components": {
        "Transform": { "position": [10, 20, 0], "rotation": [0, 0, 45] },
        "Sprite": { "texture": "assets/p.png", "color": "#ff8000", "pivot": {"x": 0, "y": 1}, "space": "Screen" },
        "RigidBody2D": { "type": "dynamic", "velocity": [1, 2] },
        "Script": { "path": "scripts/p.js", "props": { "speed": 3, "nested": {"a": [1, 2]} } }
      },
      "children": [
        { "id": "weapon", "components": { "Transform": { "position": [5, 0, 0] }, "Sprite": {} },
          "children": [ { "id": "muzzle", "active": false } ] }
      ] },
    { "id": "camera", "components": { "Camera": { "projection": "perspective", "fov": 70 } } },
    { "id": "boss", "components": { "Collider2D": { "shape": "circle", "radius": 8 } } }
  ]
})";
}  // namespace

TEST_CASE("scene: load a full scene") {
    World w;
    LoadReport r = load_scene(w, Json::parse(kScene), "test.scene.json");
    INFO(r.summary());
    CHECK(r.ok());
    CHECK(r.messages.empty());
    CHECK(r.created.size() == 5);
    CHECK(w.entity_count() == 5);
    Entity player = w.find_by_id("player");
    REQUIRE(!player.is_null());
    CHECK(w.info(player).name == "Player");
    CHECK(w.has_tag(player, "hero"));
    CHECK(w.get<Transform>(player)->position == Vec3{10, 20, 0});
    CHECK(w.get<Transform>(player)->rotation.z == 45.0f);
    const Sprite* s = w.get<Sprite>(player);
    REQUIRE(s != nullptr);
    CHECK(s->texture == "assets/p.png");
    CHECK(s->color.r == 1.0f);
    CHECK(s->color.g == doctest::Approx(128 / 255.0f));
    CHECK(s->pivot == Vec2{0, 1});
    CHECK(s->space == RenderSpace::Screen);
    CHECK(w.get<RigidBody2D>(player)->velocity == Vec2{1, 2});
    CHECK(w.get<Script>(player)->props["nested"]["a"][1] == 2);
    CHECK(w.settings().gravity2D == Vec2{0, -500});
    CHECK(w.settings().fogDensity == 0.25f);
    CHECK(w.scene_path() == "test.scene.json");
    Entity weapon = w.find_by_id("weapon");
    CHECK(w.parent(weapon) == player);
    CHECK(!w.active_in_hierarchy(w.find_by_id("muzzle")));
    CHECK(w.get<Camera>(w.find_by_id("camera"))->projection == Projection::Perspective);
    CHECK(w.get<Collider2D>(w.find_by_id("boss"))->shape == ColliderShape::Circle);
}

TEST_CASE("scene: save is canonical and round trips") {
    World a;
    LoadReport r = load_scene(a, Json::parse(kScene), "t");
    REQUIRE(r.ok());
    Json saved = save_scene(a);
    CHECK(saved["format"] == "factoria.scene/1");
    // Non-default fields (gravity2D, fogDensity, music) plus the gravity that is ALWAYS written, even at its default.
    CHECK(saved["settings"].size() == 4);
    CHECK(saved["settings"]["gravity2D"] == Json::parse("[0, -500]"));
    CHECK(saved["settings"].contains("gravity3D"));
    CHECK(saved["settings"]["gravity3D"] == Json::parse("[0, -9.81, 0]"));
    CHECK(!saved["settings"].contains("ambientLight"));  // every other default is left out
    CHECK(!saved["settings"].contains("musicVolume"));
    // Field order is the reflected order, not the order the always-written keys were added in.
    std::vector<std::string> keys;
    for (auto it = saved["settings"].begin(); it != saved["settings"].end(); ++it) keys.push_back(it.key());
    CHECK(keys == std::vector<std::string>{"gravity2D", "gravity3D", "fogDensity", "music"});
    REQUIRE(saved["entities"].size() == 3);
    const Json& player = saved["entities"][0];
    CHECK(player["id"] == "player");
    CHECK(player["tags"].size() == 2);
    CHECK(player["components"]["Transform"]["position"] == Json::parse("[10.0,20.0,0.0]"));
    CHECK(!player["components"]["Transform"].contains("scale"));
    CHECK(player["components"]["Sprite"]["space"] == "screen");
    CHECK(!player["components"]["Sprite"].contains("flipX"));
    CHECK(player["children"][0]["id"] == "weapon");
    CHECK(!player["children"][0]["components"].contains("Transform") == false);  // weapon has a non-default Transform
    CHECK(player["children"][0]["components"]["Sprite"].is_object());            // present even with all defaults
    const Json& muzzle = player["children"][0]["children"][0];
    CHECK(muzzle["active"] == false);
    CHECK(!muzzle.contains("components"));
    CHECK(saved["entities"][0].begin().key() == "id");

    World b;
    LoadReport r2 = load_scene(b, saved, "t2");
    CHECK(r2.ok());
    CHECK(r2.messages.empty());
    CHECK(save_scene(b) == saved);
    CHECK(dump_json(save_scene(b)) == dump_json(saved));
}

TEST_CASE("scene: a saved scene always shows its gravity, even at the default; nothing else is forced") {
    // A scene file without settings (or with "settings": {}) loads with the default gravity...
    World w;
    REQUIRE(load_scene(w, Json::parse(R"({"format":"factoria.scene/1","settings":{},"entities":[]})"), "t").ok());
    CHECK(w.settings().gravity2D == Vec2{0, -980});
    // ...and the writer says so: the reader of the file sees what pulls the bodies down without knowing the defaults.
    Json saved = save_scene(w);
    REQUIRE(saved["settings"].is_object());
    CHECK(saved["settings"].size() == 2);
    CHECK(saved["settings"]["gravity2D"] == Json::parse("[0, -980]"));
    CHECK(saved["settings"]["gravity3D"] == Json::parse("[0, -9.81, 0]"));
    // Reading it back changes nothing: the written gravity is the default, so saving again gives the same document.
    World again;
    REQUIRE(load_scene(again, saved, "t2").ok());
    CHECK(save_scene(again) == saved);
    // A changed gravity is written once, in the same place; the other gravity stays visible.
    w.settings().gravity2D = {0, 0};
    saved = save_scene(w);
    CHECK(saved["settings"].size() == 2);
    CHECK(saved["settings"]["gravity2D"] == Json::parse("[0, 0]"));
    CHECK(saved["settings"]["gravity3D"] == Json::parse("[0, -9.81, 0]"));
    // The 3D gravity too.
    w.settings().gravity3D = {0, -20, 0};
    saved = save_scene(w);
    CHECK(saved["settings"]["gravity3D"] == Json::parse("[0, -20, 0]"));
    // Other settings keep the non-default rule.
    w.settings().fogDensity = 0.5f;
    saved = save_scene(w);
    CHECK(saved["settings"].size() == 3);
    CHECK(saved["settings"].contains("fogDensity"));
    CHECK(!saved["settings"].contains("skyColor"));
}

TEST_CASE("scene: errors carry pointers and suggestions, loading continues") {
    const char* text = R"({
      "format": "factoria.scene/1",
      "entities": [
        { "id": "a", "components": {
            "Sprit": { "layer": 1 },
            "sprite": { "layer": 2 },
            "Camera": { "fov": "wide", "fvo": 3, "projection": "perspectiv" },
            "Light": { "intensity": 2 } },
          "colour": "red", "Sprite": {} },
        { "id": "b", "components": { "Sprite": { "colour": [1, 0, 0] } } }
      ]
    })";
    World w;
    LoadReport r = load_scene(w, Json::parse(text), "bad.scene.json");
    CHECK(!r.ok());
    CHECK(w.entity_count() == 2);  // everything else still loaded
    CHECK(has_message(r, kErr, "bad.scene.json#/entities/0/components/Sprit: Unknown component 'Sprit'"));
    CHECK(has_message(r, kErr, "Did you mean 'Sprite'?"));
    CHECK(has_message(r, kWarn, "#/entities/0/components/sprite: Component 'sprite' should be spelled 'Sprite'"));
    CHECK(has_message(r, kErr, "#/entities/0/components/Camera/fov: Field 'fov': expected a number"));
    CHECK(has_message(r, kErr, "#/entities/0/components/Camera/fvo: Unknown field 'fvo' on Camera"));
    CHECK(has_message(r, kErr,
                      "#/entities/0/components/Camera/projection: Field 'projection': unknown value \"perspectiv\""));
    CHECK(has_message(r, kErr, "Did you mean 'perspective'?"));
    CHECK(has_message(r, kWarn, "#/entities/0/colour: Unknown entity key 'colour'"));
    CHECK(has_message(r, kWarn, "put it under \"components\""));
    CHECK(has_message(r, kErr, "#/entities/1/components/Sprite/colour"));
    CHECK(has_message(r, kErr, "Did you mean 'color'?"));
    Entity a = w.find_by_id("a");
    REQUIRE(!a.is_null());
    CHECK(w.get<Sprite>(a)->layer == 2);    // the case-mismatched one was accepted
    CHECK(w.get<Camera>(a)->fov == 60.0f);  // bad value keeps default
    CHECK(w.get<Light>(a)->intensity == 2.0f);
    CHECK(r.summary().find("[error]") != std::string::npos);
    CHECK(r.error_count() >= 5);
}

TEST_CASE("scene: Shape2D diamond and PostProcess.bloomScreenSpace round trip, typos get suggestions") {
    const char* text = R"({
      "format": "factoria.scene/1",
      "entities": [
        { "id": "gem", "components": { "Shape2D": { "shape": "diamond", "size": [40, 60], "pivot": [0.5, 0.3333] } } },
        { "id": "cam", "components": { "PostProcess": { "bloomEnabled": true, "bloomScreenSpace": false } } },
        { "id": "plain", "components": { "PostProcess": { "bloomEnabled": true }, "Shape2D": {} } },
        { "id": "typo", "components": { "Shape2D": { "shape": "diamnd" }, "PostProcess": { "bloomScreenSpce": false } } }
      ]
    })";
    World w;
    LoadReport r = load_scene(w, Json::parse(text), "diamond.scene.json");
    CHECK(has_message(r, kErr, "#/entities/3/components/Shape2D/shape: Field 'shape': unknown value \"diamnd\""));
    CHECK(has_message(r, kErr, "Did you mean 'diamond'?"));
    CHECK(has_message(
        r, kErr,
        "#/entities/3/components/PostProcess/bloomScreenSpce: Unknown field 'bloomScreenSpce' on PostProcess"));
    CHECK(has_message(r, kErr, "Did you mean 'bloomScreenSpace'?"));
    REQUIRE(w.get<Shape2D>(w.find_by_id("gem")) != nullptr);
    CHECK(w.get<Shape2D>(w.find_by_id("gem"))->shape == ShapeType::Diamond);
    CHECK(w.get<Shape2D>(w.find_by_id("gem"))->size == Vec2{40, 60});
    CHECK(w.get<PostProcess>(w.find_by_id("cam"))->bloomScreenSpace == false);
    CHECK(w.get<PostProcess>(w.find_by_id("plain"))->bloomScreenSpace ==
          true);  // default: the whole frame glows (HUD included)
    CHECK(PostProcess{}.bloomScreenSpace);
    CHECK(w.get<Shape2D>(w.find_by_id("typo"))->shape == ShapeType::Rectangle);  // bad value keeps the default

    // Saved canonically: the default (true) is omitted, false and the enum name are written.
    Json saved = save_scene(w);
    CHECK(saved["entities"][0]["components"]["Shape2D"]["shape"] == "diamond");
    CHECK(saved["entities"][1]["components"]["PostProcess"]["bloomScreenSpace"] == false);
    CHECK(!saved["entities"][2]["components"]["PostProcess"].contains("bloomScreenSpace"));
    World again;
    CHECK(load_scene(again, saved, "again").ok());
    CHECK(again.get<Shape2D>(again.find_by_id("gem"))->shape == ShapeType::Diamond);
    CHECK(again.get<PostProcess>(again.find_by_id("cam"))->bloomScreenSpace == false);
}

// The Camera post-processing fields deprecated in 0.31.0 were removed in 0.33.0: an old scene or patch that still holds one is
// an error that says where the value went, never a silent drop.
TEST_CASE("scene: the removed Camera.bloom and Camera.colorFilter fields are errors that name the PostProcess") {
    const char* text = R"({
      "format": "factoria.scene/1",
      "entities": [
        { "id": "cam", "components": { "Camera": { "fov": 50, "bloom": true, "colorFilter": "greyscale" } } }
      ]
    })";
    World w;
    LoadReport r = load_scene(w, Json::parse(text), "old.scene.json");
    CHECK(r.error_count() == 2);
    CHECK(has_message(r, kErr, "old.scene.json"));
    CHECK(has_message(r, kErr, "#/entities/0/components/Camera/bloom: Unknown field 'bloom' on Camera"));
    CHECK(
        has_message(r, kErr, "Camera.bloom was removed in 0.33.0: add a PostProcess component to the camera's entity"));
    CHECK(has_message(r, kErr, "#/entities/0/components/Camera/colorFilter: Unknown field 'colorFilter' on Camera"));
    CHECK(has_message(r, kErr, "Camera.colorFilter was removed in 0.33.0"));
    CHECK(has_message(r, kErr, "colorFilterEnabled"));
    // The other fields of the component still load.
    REQUIRE(w.get<Camera>(w.find_by_id("cam")) != nullptr);
    CHECK(w.get<Camera>(w.find_by_id("cam"))->fov == 50.0f);

    // A patch (scene.set_component, a script's entity.set) says the same.
    const TypeInfo* camType = TypeRegistry::global().find("Camera");
    REQUIRE(camType);
    auto patched = patch_component(w, w.find_by_id("cam"), *camType, Json::object({{"bloomRadius", 40}}));
    REQUIRE_FALSE(patched.ok());
    CHECK(patched.error().to_string().find("Camera.bloomRadius was removed in 0.33.0") != std::string::npos);
    // Any other typo keeps the did-you-mean.
    auto typo = patch_component(w, w.find_by_id("cam"), *camType, Json::object({{"farPlan", 40}}));
    REQUIRE_FALSE(typo.ok());
    CHECK(typo.error().to_string().find("farPlane") != std::string::npos);
}

TEST_CASE(
    "scene: Camera.viewport defaults to the whole screen, round trips, and a bad rectangle is an error with a hint") {
    const char* text = R"({
      "format": "factoria.scene/1",
      "entities": [
        { "id": "whole", "components": { "Camera": {} } },
        { "id": "left", "components": { "Camera": { "viewport": [0, 0, 0.5, 1], "depth": 1 } } },
        { "id": "quarter", "components": { "Camera": { "viewport": [0.5, 0.5, 0.5, 0.5] } } },
        { "id": "past", "components": { "Camera": { "viewport": [0.5, 0, 0.75, 1] } } },
        { "id": "empty", "components": { "Camera": { "viewport": [0, 0, 0, 1] } } },
        { "id": "outside", "components": { "Camera": { "viewport": [-0.1, 0, 0.5, 1] } } }
      ]
    })";
    World w;
    LoadReport r = load_scene(w, Json::parse(text), "split.scene.json");
    CHECK((Camera{}.viewport == Rect{0, 0, 1, 1}));
    CHECK((w.get<Camera>(w.find_by_id("left"))->viewport == Rect{0, 0, 0.5f, 1}));
    CHECK(has_message(r, kErr, "#/entities/3/components/Camera/viewport"));
    CHECK(has_message(r, kErr, "past the edge of the screen"));
    CHECK(has_message(r, kErr, "Left half: [0, 0, 0.5, 1]"));
    CHECK(has_message(r, kErr, "#/entities/4/components/Camera/viewport"));
    CHECK(has_message(r, kErr, "#/entities/5/components/Camera/viewport"));
    CHECK(!has_message(r, kErr, "#/entities/1/components/Camera/viewport"));
    CHECK(!has_message(r, kErr, "#/entities/2/components/Camera/viewport"));
    // Saved canonically: the default (the whole screen) is omitted.
    Json saved = save_scene(w);
    CHECK(!saved["entities"][0]["components"]["Camera"].contains("viewport"));
    CHECK(saved["entities"][1]["components"]["Camera"]["viewport"] == Json::array({0, 0, 0.5, 1}));
}

TEST_CASE("scene: a number outside a field's range() is an error at its pointer, reported once and never clamped") {
    TempProject p;
    REQUIRE(fs::write_text("prefabs/ball.prefab.json", R"({
      "format": "factoria.prefab/1",
      "entity": { "id": "ball", "components": { "Shape2D": { "shape": "polygon", "sides": 200 } } }})")
                .ok());
    World w;
    LoadReport r = load_scene(w, Json::parse(R"({
      "format": "factoria.scene/1",
      "settings": { "musicVolume": 5 },
      "entities": [
        { "id": "poly", "components": { "Shape2D": { "shape": "polygon", "sides": 200 }, "Camera": { "fov": 0.5 } } },
        { "id": "tiny", "components": { "Shape2D": { "shape": "star", "points": 2 } } },
        { "id": "fine", "components": { "Shape2D": { "shape": "polygon", "sides": 64 } } },
        { "prefab": "prefabs/ball.prefab.json" }
      ]})"),
                              "ranges.scene.json");
    INFO(r.summary());
    CHECK(!r.ok());
    CHECK(r.error_count() == 5);

    // File, JSON pointer, the value and the allowed range, and what to use instead.
    CHECK(has_message(r, kErr,
                      "ranges.scene.json#/entities/0/components/Shape2D/sides: Field 'sides': value 200 is outside the "
                      "allowed range 3..64"));
    CHECK(has_message(r, kErr, "Use a value from 3 to 64 (both allowed); the nearest is 64."));
    CHECK(has_message(r, kErr,
                      "ranges.scene.json#/entities/0/components/Camera/fov: Field 'fov': value 0.5 is outside the "
                      "allowed range 1..179"));
    CHECK(has_message(r, kErr, "the nearest is 1."));
    CHECK(has_message(
        r, kErr, "#/entities/1/components/Shape2D/points: Field 'points': value 2 is outside the allowed range 3..64"));
    CHECK(
        has_message(r, kErr, "#/settings/musicVolume: Field 'musicVolume': value 5 is outside the allowed range 0..1"));
    CHECK(has_message(r, kErr,
                      "#/entities/3/components/Shape2D/sides: Field 'sides': value 200 is outside the allowed range "
                      "3..64"));  // via a prefab
    CHECK(has_message(r, kErr, "expanded from prefab 'prefabs/ball.prefab.json'"));
    int mentions = 0;
    for (const auto& m : r.messages)
        if (m.pointer == "/entities/0/components/Shape2D/sides") ++mentions;
    CHECK(mentions == 1);

    // The entity still loads and the bad field keeps its default (the file says 200, the world does not pretend 64).
    const Shape2D defaults;
    CHECK(w.get<Shape2D>(w.find_by_id("poly"))->sides == defaults.sides);
    CHECK(w.get<Camera>(w.find_by_id("poly"))->fov == 60.0f);
    CHECK(w.get<Shape2D>(w.find_by_id("fine"))->sides == 64);  // the limits themselves are allowed
}

TEST_CASE("scene: Shape2D polygon and star, ParticleEmitter space and anchor round trip with defaults") {
    const char* text = R"({
      "format": "factoria.scene/1",
      "entities": [
        { "id": "oct", "components": { "Shape2D": { "shape": "polygon", "sides": 8 } } },
        { "id": "star", "components": { "Shape2D": { "shape": "star", "points": 7, "innerRadius": 0.4 } } },
        { "id": "plain", "components": { "Shape2D": { "shape": "star" }, "ParticleEmitter": {} } },
        { "id": "hud", "components": { "ParticleEmitter": { "space": "screen", "anchor": [1, 0] } } },
        { "id": "typo", "components": { "Shape2D": { "shape": "polgon" } } }
      ]
    })";
    World w;
    LoadReport r = load_scene(w, Json::parse(text), "stars.scene.json");
    CHECK(has_message(r, kErr, "Did you mean 'polygon'?"));
    CHECK(w.get<Shape2D>(w.find_by_id("oct"))->shape == ShapeType::Polygon);
    CHECK(w.get<Shape2D>(w.find_by_id("oct"))->sides == 8);
    CHECK(w.get<Shape2D>(w.find_by_id("star"))->shape == ShapeType::Star);
    CHECK(w.get<Shape2D>(w.find_by_id("star"))->points == 7);
    CHECK(w.get<Shape2D>(w.find_by_id("star"))->innerRadius == doctest::Approx(0.4f));
    const Shape2D defaults;  // 6 sides, 5 points, notches at half the outer radius
    CHECK(defaults.sides == 6);
    CHECK(defaults.points == 5);
    CHECK(defaults.innerRadius == doctest::Approx(0.5f));
    CHECK(w.get<Shape2D>(w.find_by_id("plain"))->points == 5);
    CHECK(w.get<ParticleEmitter>(w.find_by_id("plain"))->space == RenderSpace::World);
    CHECK(w.get<ParticleEmitter>(w.find_by_id("hud"))->space == RenderSpace::Screen);
    CHECK(w.get<ParticleEmitter>(w.find_by_id("hud"))->anchor == Vec2{1, 0});

    Json saved = save_scene(w);
    CHECK(saved["entities"][0]["components"]["Shape2D"]["shape"] == "polygon");
    CHECK(saved["entities"][0]["components"]["Shape2D"]["sides"] == 8);
    CHECK(saved["entities"][1]["components"]["Shape2D"]["shape"] == "star");
    CHECK(!saved["entities"][2]["components"]["Shape2D"].contains("points"));  // defaults are omitted
    CHECK(saved["entities"][3]["components"]["ParticleEmitter"]["space"] == "screen");
    World again;
    CHECK(load_scene(again, saved, "again").ok());
    CHECK(again.get<Shape2D>(again.find_by_id("star"))->innerRadius == doctest::Approx(0.4f));
    CHECK(again.get<ParticleEmitter>(again.find_by_id("hud"))->space == RenderSpace::Screen);
    CHECK(again.get<ParticleEmitter>(again.find_by_id("hud"))->anchor == Vec2{1, 0});
}

TEST_CASE("scene: structural problems are reported, not crashed on") {
    World w;
    CHECK(!load_scene(w, Json::array(), "x").ok());
    CHECK(!load_scene(w, Json::parse(R"({"format":"factoria.prefab/1","entity":{}})"), "x").ok());
    LoadReport r = load_scene(w, Json::parse(R"({"entities": {"a":1}})"), "x");
    CHECK(has_message(r, kWarn, "Missing \"format\""));
    CHECK(has_message(r, kErr, "'entities' must be an array"));
    r = load_scene(
        w,
        Json::parse(
            R"({"format":"factoria.scene/1","entties":[], "entities":[5, {"components":[{"type":"Sprite"}]}, {"tags":"x"}]})"),
        "x");
    CHECK(has_message(r, kWarn, "Unknown top-level key 'entties'"));
    CHECK(has_message(r, kWarn, "Did you mean 'entities'"));
    CHECK(has_message(r, kErr, "#/entities/0: entity must be a JSON object"));
    CHECK(has_message(r, kErr, "'components' must be an object"));
    CHECK(has_message(r, kErr, "'tags' must be an array of strings"));
    r = load_scene(w, Json::parse(R"({"format":"factoria.scene/1","settings":{"gravty2D":[0,0]},"entities":[]})"), "x");
    CHECK(has_message(r, kErr, "#/settings/gravty2D: Unknown scene setting"));
    CHECK(has_message(r, kErr, "Did you mean 'gravity2D'"));
    r = load_scene(w, Json::parse(R"({"format":"factoria.scene/1","entities":[{"components":{"EntityInfo":{}}}]})"),
                   "x");
    CHECK(has_message(r, kErr, "EntityInfo is not a component entry"));
    auto f = load_scene_file(w, "nope/missing.scene.json");
    CHECK(!f.ok());
    CHECK(f.messages[0].message.find("File not found") != std::string::npos);
}

TEST_CASE("scene: duplicate ids are renamed with a warning") {
    World w;
    LoadReport r =
        load_scene(w, Json::parse(R"({"format":"factoria.scene/1","entities":[{"id":"x"},{"id":"x"}]})"), "d");
    CHECK(r.ok());
    CHECK(has_message(r, kWarn, "id 'x' is already used; renamed to 'x_2'"));
    CHECK(!w.find_by_id("x_2").is_null());
}

TEST_CASE("scene: Entity fields reference entities defined later") {
    // A test component with an Entity field.
    struct Follow {
        Entity target;
        float speed = 1;
    };
    auto& reg = TypeRegistry::global();
    if (!reg.of<Follow>()) {
        reg.add<Follow>("FollowTest", "Follows a target.", "Test")
            .field("target", &Follow::target, "Entity to follow.")
            .field("speed", &Follow::speed, "Speed.");
    }
    const TypeInfo& ft = *reg.of<Follow>();

    World w;
    LoadReport r = load_scene(w, Json::parse(R"({
      "format":"factoria.scene/1",
      "entities":[
        {"id":"chaser","components":{"FollowTest":{"target":"prey","speed":3}}},
        {"id":"prey"},
        {"id":"lost","components":{"FollowTest":{"target":"prye"}}},
        {"id":"nullref","components":{"FollowTest":{"target":null}}},
        {"id":"bad","components":{"FollowTest":{"target":5}}}
      ]})"),
                              "e");
    CHECK(has_message(r, kErr, "#/entities/2/components/FollowTest/target: No entity with id 'prye'"));
    CHECK(has_message(r, kErr, "Did you mean 'prey'"));
    CHECK(has_message(r, kErr, "#/entities/4/components/FollowTest/target"));
    CHECK(r.error_count() == 2);
    Entity chaser = w.find_by_id("chaser");
    CHECK(w.get<Follow>(chaser)->target == w.find_by_id("prey"));
    CHECK(w.get<Follow>(chaser)->speed == 3.0f);
    CHECK(w.get<Follow>(w.find_by_id("lost"))->target.is_null());

    Json saved = save_scene(w);
    CHECK(saved["entities"][0]["components"]["FollowTest"]["target"] == "prey");
    CHECK(!saved["entities"][3]["components"]["FollowTest"].contains("target"));

    // patch_component resolves ids immediately.
    Entity prey = w.find_by_id("prey");
    CHECK(patch_component(w, prey, ft, Json::parse(R"({"target":"chaser"})")).ok());
    CHECK(w.get<Follow>(prey)->target == chaser);
    auto bad = patch_component(w, prey, ft, Json::parse(R"({"target":"nobody","speed":9})"));
    CHECK(!bad.ok());
    CHECK(w.get<Follow>(prey)->speed == 1.0f);  // all-or-nothing
}

TEST_CASE("scene: patch_component adds, patches and rolls back") {
    World w;
    Entity e = w.create("e", "e");
    const TypeInfo& sprite = World::type_of<Sprite>();
    REQUIRE(patch_component(w, e, sprite, Json::parse(R"({"layer": 3, "color": "blue"})")).ok());
    CHECK(w.get<Sprite>(e)->layer == 3);
    CHECK(w.get<Sprite>(e)->color == Color::blue());
    auto bad = patch_component(w, e, sprite, Json::parse(R"({"layer": 9, "flipX": "yes"})"));
    REQUIRE(!bad.ok());
    CHECK(bad.error().message.find("flipX") != std::string::npos);
    CHECK(w.get<Sprite>(e)->layer == 3);

    const TypeInfo& cam = World::type_of<Camera>();
    CHECK(!patch_component(w, e, cam, Json::parse(R"({"fov": 500})")).ok());
    CHECK(!w.has<Camera>(e));  // newly added component rolled back

    // EntityInfo patches go through the id table.
    const TypeInfo& info = World::type_of<EntityInfo>();
    CHECK(patch_component(w, e, info, Json::parse(R"({"id":"renamed","tags":["t"],"name":"N"})")).ok());
    CHECK(w.find_by_id("renamed") == e);
    CHECK(w.find_by_id("e").is_null());
    CHECK(w.has_tag(e, "t"));
}

TEST_CASE("scene: component_to_json and entity_to_json options") {
    World w;
    Entity e = w.create("Box", "box");
    w.add<SpriteAnimator>(e).time = 2.5f;
    CHECK(component_to_json(w, e, World::type_of<SpriteAnimator>()).empty());  // runtime-only + defaults
    Json rt = component_to_json(w, e, World::type_of<SpriteAnimator>(), false, true);
    CHECK(rt["time"] == 2.5);
    Json full = component_to_json(w, e, World::type_of<Transform>(), true);
    CHECK(full.size() == 3);

    EntityJsonOptions all;
    all.includeDefaults = true;
    Json j = entity_to_json(w, e, all);
    CHECK(j["tags"].is_array());
    CHECK(j["active"] == true);
    CHECK(j["components"]["Transform"]["scale"] == Json::parse("[1.0,1.0,1.0]"));
    EntityJsonOptions noKids;
    noKids.includeChildren = false;
    Entity kid = w.create("Kid", "kid");
    w.set_parent(kid, e);
    CHECK(entity_to_json(w, e).contains("children"));
    CHECK(!entity_to_json(w, e, noKids).contains("children"));
}

TEST_CASE("scene: additive load and parent option") {
    World w;
    load_scene(w,
               Json::parse(R"({"format":"factoria.scene/1","settings":{"fogDensity":1},"entities":[{"id":"holder"}]})"),
               "a");
    SceneLoadOptions opts;
    opts.additive = true;
    opts.parent = w.find_by_id("holder");
    LoadReport r = load_scene(
        w,
        Json::parse(R"({"format":"factoria.scene/1","settings":{"fogDensity":5},"entities":[{"id":"x"},{"id":"y"}]})"),
        "b", opts);
    CHECK(r.ok());
    CHECK(w.entity_count() == 3);
    CHECK(w.children(opts.parent).size() == 2);
    CHECK(w.settings().fogDensity == 1.0f);  // additive loads keep existing settings
    // Non-additive replaces everything.
    load_scene(w, Json::parse(R"({"format":"factoria.scene/1","entities":[{"id":"only"}]})"), "c");
    CHECK(w.entity_count() == 1);
    CHECK(w.settings().fogDensity == 0.0f);
}

TEST_CASE("scene: prefab instantiation with overrides") {
    TempProject p;
    REQUIRE(fs::write_text("prefabs/enemy.prefab.json", R"({
      "format": "factoria.prefab/1",
      "entity": {
        "id": "enemy", "name": "Enemy", "tags": ["enemy"],
        "components": {
          "Transform": { "scale": [2, 2, 1] },
          "Sprite": { "texture": "assets/enemy.png", "layer": 3 },
          "RigidBody2D": {}
        },
        "children": [ { "id": "eye", "components": { "Sprite": { "color": "red" } } } ]
      }})")
                .ok());

    World w;
    LoadReport report;
    Entity a = instantiate_prefab(w, "prefabs/enemy.prefab.json", kNullEntity, report);
    Entity b = instantiate_prefab(
        w, "prefabs/enemy.prefab.json", kNullEntity, report,
        Json::parse(
            R"({"name":"Boss","components":{"Transform":{"position":[5,6,0]},"Sprite":{"layer":9}},"children":[{"id":"hat"}]})"));
    INFO(report.summary());
    CHECK(report.ok());
    CHECK(report.messages.empty());  // id collisions from prefab instances are silent
    REQUIRE(!a.is_null());
    REQUIRE(!b.is_null());
    CHECK(w.id_of(a) == "enemy");
    CHECK(w.id_of(b) == "enemy_2");
    CHECK(w.info(b).name == "Boss");
    CHECK(w.has_tag(b, "enemy"));
    CHECK(w.get<Transform>(b)->position == Vec3{5, 6, 0});
    CHECK(w.get<Transform>(b)->scale == Vec3{2, 2, 1});  // deep merge kept the prefab's scale
    CHECK(w.get<Sprite>(b)->layer == 9);
    CHECK(w.get<Sprite>(b)->texture == "assets/enemy.png");
    CHECK(w.get<Sprite>(a)->layer == 3);
    CHECK(w.children(b).size() == 2);  // eye + hat
    CHECK(w.children(a).size() == 1);
    CHECK(report.created.size() == 5);

    // Scene entity referencing a prefab, placed under a parent.
    Entity parent = w.create("p", "p");
    LoadReport r2;
    Entity c = instantiate_prefab(w, "prefabs/enemy.prefab.json", parent, r2);
    CHECK(w.parent(c) == parent);

    World s;
    LoadReport r3 = load_scene(s, Json::parse(R"({"format":"factoria.scene/1","entities":[
        {"id":"g1","prefab":"prefabs/enemy.prefab.json","components":{"Sprite":{"layer":"top"}}},
        {"id":"g2","prefab":"prefabs/nope.prefab.json"}]})"),
                               "main.scene.json");
    CHECK(has_message(r3, kErr, "#/entities/0/components/Sprite/layer"));
    CHECK(has_message(r3, kErr, "expanded from prefab 'prefabs/enemy.prefab.json'"));
    CHECK(has_message(r3, kErr, "#/entities/1/prefab: File not found"));
    CHECK(s.entity_count() == 3);  // g1 + eye, plus empty g2 (error reported)

    // make_prefab -> save -> instantiate round trip.
    Json prefab = make_prefab(w, a);
    CHECK(prefab["format"] == "factoria.prefab/1");
    REQUIRE(save_json_file("prefabs/copy.prefab.json", prefab).ok());
    World w2;
    LoadReport r4;
    Entity copy = instantiate_prefab(w2, "prefabs/copy.prefab.json", kNullEntity, r4);
    CHECK(r4.ok());
    CHECK(entity_to_json(w2, copy) == entity_to_json(w, a));
}

TEST_CASE("scene: scene files save and load via fs") {
    TempProject p;
    World a;
    REQUIRE(load_scene(a, Json::parse(kScene), "t").ok());
    REQUIRE(save_scene_file(a, "scenes/out.scene.json").ok());
    World b;
    LoadReport r = load_scene_file(b, "scenes/out.scene.json");
    CHECK(r.ok());
    CHECK(b.scene_path() == "scenes/out.scene.json");
    CHECK(save_scene(a) == save_scene(b));
}

TEST_CASE("scene: generated JSON schemas validate scenes") {
    Json schema = scene_json_schema();
    CHECK(schema["$defs"].contains("Sprite"));
    CHECK(schema["$defs"].contains("Entity"));
    CHECK(schema["$defs"]["Sprite"]["properties"]["space"]["enum"] == Json::parse(R"(["world","screen"])"));
    CHECK(schema["$defs"]["Sprite"]["properties"]["texture"]["description"].get<std::string>().size() > 10);
    CHECK(!schema["$defs"].contains("EntityInfo"));
    CHECK(schema["$defs"]["Entity"]["properties"]["components"]["properties"].contains("Transform"));
    CHECK(!schema["$defs"]["Entity"]["properties"]["components"]["properties"].contains("SceneSettings"));

    World w;
    REQUIRE(load_scene(w, Json::parse(kScene), "t").ok());
    auto errors = validate_json(schema, save_scene(w));
    for (auto& e : errors) INFO(e.to_string());
    CHECK(errors.empty());

    auto bad = validate_json(schema, Json::parse(R"({"format":"factoria.scene/1","entities":[
        {"id":"a","children":[{"components":{"Sprite":{"space":"wrold"},"Sprit":{}}}]}]})"));
    REQUIRE(bad.size() == 2);
    bool sawEnum = false, sawComp = false;
    for (auto& e : bad) {
        if (e.pointer == "/entities/0/children/0/components/Sprite/space") {
            sawEnum = true;
            CHECK(e.hint.find("Did you mean 'world'") != std::string::npos);
        }
        if (e.pointer == "/entities/0/children/0/components/Sprit") {
            sawComp = true;
            CHECK(e.hint.find("Did you mean 'Sprite'") != std::string::npos);
        }
    }
    CHECK(sawEnum);
    CHECK(sawComp);

    Json prefab = prefab_json_schema();
    CHECK(prefab["required"].size() == 2);
    CHECK(validate_json(prefab, make_prefab(w, w.find_by_id("player"))).empty());
}

// ---------------------------------------------------------------- sibling order and prefab child overrides (M26.20) --
namespace {
std::string kids(const World& w, Entity parent) {
    std::string out;
    for (Entity c : w.children(parent)) out += (out.empty() ? "" : ",") + w.id_of(c);
    return out;
}
}  // namespace

TEST_CASE("scene: set_parent puts a child at an index, also within the same parent") {
    World w;
    Entity p = w.create("p", "p");
    Entity a = w.create("a", "a"), b = w.create("b", "b"), c = w.create("c", "c"), d = w.create("d", "d");
    w.set_parent(a, p);
    w.set_parent(b, p);
    w.set_parent(c, p);
    CHECK(kids(w, p) == "a,b,c");
    w.set_parent(d, p, false, 0);  // insert first
    CHECK(kids(w, p) == "d,a,b,c");
    w.set_parent(c, p, false, 1);  // move within the same parent
    CHECK(kids(w, p) == "d,c,a,b");
    w.set_parent(d, p, false, 3);  // 3 = last of the 3 others
    CHECK(kids(w, p) == "c,a,b,d");
    w.set_parent(a, p);  // no index = last
    CHECK(kids(w, p) == "c,b,d,a");
    w.set_parent(c, p, false, 99);  // the World clamps; commands and scripts check first
    CHECK(kids(w, p) == "b,d,a,c");
    // Ranges for callers that validate.
    CHECK(w.check_child_index(p, c, 0).empty());
    CHECK(w.check_child_index(p, c, 3).empty());            // 3 other children
    CHECK(w.check_child_index(p, kNullEntity, 4).empty());  // a new entity: 4 children, 4 = last
    CHECK(w.check_child_index(p, c, 4).find("0 to 3") != std::string::npos);
    CHECK(!w.check_child_index(p, c, -1).empty());
    CHECK(!w.check_child_index(p, c, 0.5).empty());
    CHECK(w.check_child_index(kNullEntity, c, 0).find("needs a parent") != std::string::npos);
}

TEST_CASE("scene: the child order survives save_scene and load_scene") {
    World w;
    Entity p = w.create("p", "p");
    for (const char* id : {"a", "b", "c"}) w.set_parent(w.create(id, id), p);
    w.set_parent(w.find_by_id("c"), p, false, 0);
    CHECK(kids(w, p) == "c,a,b");
    Json saved = save_scene(w);
    World w2;
    LoadReport r = load_scene(w2, saved, "round");
    REQUIRE(r.ok());
    CHECK(kids(w2, w2.find_by_id("p")) == "c,a,b");
    // entity_from_json with an index
    LoadReport r2;
    Entity n = entity_from_json(w2, Json::parse(R"({"id":"n"})"), w2.find_by_id("p"), r2, "x", "", 1);
    REQUIRE(!n.is_null());
    CHECK(kids(w2, w2.find_by_id("p")) == "c,n,a,b");
}

TEST_CASE("scene: a prefab reference overrides the prefab's children") {
    TempProject p;
    REQUIRE(fs::write_text("prefabs/panel.prefab.json", R"({
      "format": "factoria.prefab/1",
      "entity": {
        "id": "panel", "components": { "Sprite": { "layer": 1 } },
        "children": [
          { "id": "title", "name": "Title", "components": { "Sprite": { "layer": 2, "texture": "assets/t.png" } } },
          { "name": "Row", "children": [ { "id": "ok", "name": "Ok", "components": { "Sprite": { "layer": 3 } } } ] }
        ]
      }})")
                .ok());
    World w;
    LoadReport r = load_scene(w, Json::parse(R"({"format":"factoria.scene/1","entities":[
        { "id": "a", "prefab": "prefabs/panel.prefab.json",
          "overrides": { "title": { "components": { "Sprite": { "layer": 20 } }, "tags": ["big"] },
                         "Row/Ok": { "name": "Done", "components": { "Sprite": { "layer": 30 } } } } },
        { "id": "b", "prefab": "prefabs/panel.prefab.json", "overrides": { "Ok": { "components": { "Sprite": { "layer": 31 } } } } },
        { "id": "c", "prefab": "prefabs/panel.prefab.json" }
      ]})"),
                              "scene.json");
    INFO(r.summary());
    REQUIRE(r.ok());
    auto layer_under = [&](Entity root, const char* name) {
        for (Entity e : w.entities())
            if (w.is_ancestor(root, e) && w.info(e).name == name) return w.get<Sprite>(e)->layer;
        return -999;
    };
    Entity a = w.find_by_id("a"), b = w.find_by_id("b"), c = w.find_by_id("c");
    REQUIRE((!a.is_null() && !b.is_null() && !c.is_null()));
    CHECK(layer_under(a, "Title") == 20);
    CHECK(layer_under(a, "Done") == 30);
    CHECK(layer_under(b, "Title") == 2);
    CHECK(layer_under(b, "Ok") == 31);  // found by name anywhere
    CHECK(layer_under(c, "Title") == 2);
    CHECK(layer_under(c, "Ok") == 3);
    for (Entity e : w.children(a))
        if (w.info(e).name == "Title") {
            CHECK(w.has_tag(e, "big"));
            CHECK(w.get<Sprite>(e)->texture == "assets/t.png");  // deep merge kept the rest
        }

    // The same through instantiate_prefab (world.spawnPrefab) with a place among the siblings.
    Entity host = w.create("host", "host");
    w.set_parent(w.create("first", "first"), host);
    LoadReport r2;
    Entity d = instantiate_prefab(w, "prefabs/panel.prefab.json", host, r2,
                                  Json::parse(R"({"overrides":{"title":{"components":{"Sprite":{"layer":44}}}}})"), 0);
    INFO(r2.summary());
    REQUIRE(r2.ok());
    CHECK(w.children(host).front() == d);
    CHECK(layer_under(d, "Title") == 44);

    // Typos: an unknown child, a key of the override and a field are errors that suggest the fix.
    World w3;
    LoadReport bad = load_scene(w3, Json::parse(R"({"format":"factoria.scene/1","entities":[
        { "prefab": "prefabs/panel.prefab.json", "overrides": { "titel": { "components": { "Sprite": { "layer": 5 } } } } },
        { "prefab": "prefabs/panel.prefab.json", "overrides": { "title": { "component": {} } } },
        { "prefab": "prefabs/panel.prefab.json", "overrides": { "title": { "components": { "Sprite": { "layr": 5 } } } } }
      ]})"),
                                "bad.json");
    CHECK(!bad.ok());
    CHECK(has_message(bad, kErr, "/entities/0/overrides/titel"));
    CHECK(has_message(bad, kErr, "has no child 'titel'"));
    CHECK(has_message(bad, kErr, "Did you mean 'title'?"));
    CHECK(has_message(bad, kErr, "Unknown key 'component'"));
    CHECK(has_message(bad, kErr, "Did you mean 'components'?"));
    CHECK(has_message(bad, kErr, "Unknown field 'layr' on Sprite"));
    CHECK(has_message(bad, kErr, "Did you mean 'layer'?"));
}

TEST_CASE("load_scene: a duplicate id warning explains scenes saved with script-spawned entities") {
    World w;
    Json scene = Json::parse(R"({"format":"factoria.scene/1","entities":[{"id":"a"},{"id":"a"}]})");
    LoadReport r = load_scene(w, scene, "dup.scene.json");
    REQUIRE(r.messages.size() == 1);
    CHECK(r.messages[0].hint.find("script") != std::string::npos);
}

TEST_CASE("serialize: nothing is created under a parent that is being destroyed") {
    World w;
    Entity parent = w.create("Parent", "parent");
    Entity kid = w.create("Kid", "kid");
    w.set_parent(kid, parent);
    w.destroy(parent);
    const std::size_t before = w.entities().size();

    LoadReport r;
    Entity e = entity_from_json(w, Json::parse(R"({"id":"orphan","components":{"Transform":{"position":[5,0,0]}}})"),
                                parent, r, "spawn");
    CHECK(e.is_null());
    REQUIRE_FALSE(r.ok());
    CHECK(r.messages[0].message.find("'parent'") != std::string::npos);
    CHECK(r.messages[0].message.find("being destroyed") != std::string::npos);
    CHECK_FALSE(r.messages[0].hint.empty());
    CHECK(r.created.empty());
    CHECK(w.entities().size() == before);  // not even a half-made entity
    CHECK(w.find_by_id("orphan").is_null());

    // A child of the destroyed entity is refused the same way, a prefab too, and a live parent still works.
    LoadReport r2;
    CHECK(entity_from_json(w, Json::parse(R"({"id":"orphan2"})"), kid, r2, "spawn").is_null());
    CHECK_FALSE(r2.ok());
    LoadReport r3;
    CHECK(instantiate_prefab(w, "prefabs/does-not-matter.prefab.json", parent, r3).is_null());
    REQUIRE_FALSE(r3.ok());
    CHECK(r3.messages[0].message.find("being destroyed") != std::string::npos);

    Entity live = w.create("Live", "live");
    LoadReport r4;
    Entity ok = entity_from_json(w, Json::parse(R"({"id":"child"})"), live, r4, "spawn");
    CHECK(r4.ok());
    CHECK(w.parent(ok) == live);
}

// A deprecated component or field (core/deprecation.h) still loads; the first load in the process says what replaces it, as a
// warning of the report, with the JSON pointer. The entries here are test-only: the real deprecated section ships empty.
TEST_CASE("scene: a deprecated field warns once with its replacement and still loads") {
    struct TableGuard {
        TableGuard() {
            Deprecations::global().set(Json::parse(R"({"components": {
                "Sprite.flipX": {"since": "0.30.0", "use": "Sprite.flipY", "note": "Mirror with scale.x instead."},
                "Collider2D": {"since": "0.30.0", "use": "", "note": "Use a Body2D shape."}}})"));
        }
        ~TableGuard() { Deprecations::global().clear(); }
    } guard;
    const char* scene = R"({"format":"factoria.scene/1","entities":[
        {"id":"a","components":{"Sprite":{"flipX":true},"Collider2D":{"shape":"circle","radius":8}}},
        {"id":"b","components":{"Sprite":{"flipX":true}}}]})";
    World w;
    LoadReport r = load_scene(w, Json::parse(scene), "t.scene.json");
    INFO(r.summary());
    CHECK(r.ok());  // deprecated is not an error
    REQUIRE(!w.find_by_id("a").is_null());
    CHECK(w.get<Sprite>(w.find_by_id("a"))->flipX);  // the value was applied
    CHECK(w.get<Sprite>(w.find_by_id("b"))->flipX);
    int fieldWarnings = 0, componentWarnings = 0;
    for (const auto& m : r.messages) {
        if (m.severity != kWarn) continue;
        if (m.message.find("component field 'Sprite.flipX'") != std::string::npos) {
            ++fieldWarnings;
            CHECK(m.message.find("Use 'Sprite.flipY' instead") != std::string::npos);
            CHECK(m.message.find("removed in 0.32.0") != std::string::npos);
            CHECK(m.pointer == "/entities/0/components/Sprite/flipX");
        }
        if (m.message.find("component 'Collider2D'") != std::string::npos) {
            ++componentWarnings;
            CHECK(m.message.find("no replacement") != std::string::npos);
        }
    }
    CHECK(fieldWarnings == 1);  // two entities use it, the process is told once
    CHECK(componentWarnings == 1);
    World again;
    LoadReport r2 = load_scene(again, Json::parse(scene), "t.scene.json");
    CHECK(r2.messages.empty());  // nothing more until the warnings are reset (the editor does at a project load)
    Deprecations::global().reset_warned();
    World third;
    CHECK(has_message(load_scene(third, Json::parse(scene), "t.scene.json"), kWarn, "Sprite.flipX"));
}

// patch_component (scene.set_component, a script's entity.add and entity.set) does not return the load report: the deprecation
// warning it takes from the once-per-process table goes to the log, or it would be used up unseen.
TEST_CASE("scene: patching a deprecated field logs the warning once and still applies the value") {
    Deprecations::global().set(Json::parse(R"({"components": {
        "Sprite.flipX": {"since": "0.30.0", "use": "Sprite.flipY", "note": ""}}})"));
    struct Clear {
        ~Clear() { Deprecations::global().clear(); }
    } clear;
    std::vector<std::string> lines;
    const int sink = add_log_sink([&lines](const LogEntry& e) {
        if (e.category == "deprecated") lines.push_back(e.message);
    });
    World w;
    Entity e = w.create("e", "e");
    CHECK(patch_component(w, e, World::type_of<Sprite>(), Json::parse(R"({"flipX":true})")).ok());
    CHECK(patch_component(w, e, World::type_of<Sprite>(), Json::parse(R"({"flipX":false})")).ok());
    remove_log_sink(sink);
    CHECK(w.get<Sprite>(e)->flipX == false);
    REQUIRE(lines.size() == 1);
    CHECK(lines[0].find("component field 'Sprite.flipX'") != std::string::npos);
    CHECK(lines[0].find("Use 'Sprite.flipY' instead") != std::string::npos);
}

// A patch that fails on another field still says what is deprecated in it: the warning was taken from the table, so it would not
// be given again.
TEST_CASE("scene: a patch that fails on another field still logs the deprecation warning, once") {
    Deprecations::global().set(Json::parse(R"({"components": {
        "Sprite.flipX": {"since": "0.30.0", "use": "Sprite.flipY", "note": ""}}})"));
    struct Clear {
        ~Clear() { Deprecations::global().clear(); }
    } clear;
    std::vector<std::string> lines;
    const int sink = add_log_sink([&lines](const LogEntry& e) {
        if (e.category == "deprecated") lines.push_back(e.message);
    });
    World w;
    Entity e = w.create("e", "e");
    CHECK_FALSE(patch_component(w, e, World::type_of<Sprite>(), Json::parse(R"({"flipX":true,"noSuchField":1})")).ok());
    CHECK(patch_component(w, e, World::type_of<Sprite>(), Json::parse(R"({"flipX":true})")).ok());
    remove_log_sink(sink);
    REQUIRE(lines.size() == 1);
    CHECK(lines[0].find("component field 'Sprite.flipX'") != std::string::npos);
}

TEST_CASE("serialize: a component the player's profile leaves out gets the teaching error, with its pointer and no "
          "suggestion") {
    ensure_builtin_components();
    TypeRegistry& reg = TypeRegistry::global();
    // A name no real component has, so the case does not depend on which features this tree builds.
    reg.mark_unavailable("ProofGhost3D", Feature::Mesh3D);
    const char* text = R"({
      "name": "t",
      "entities": [
        { "id": "ok", "components": { "Sprite": {} } },
        { "id": "a", "components": { "ProofGhost3D": { "x": 1 }, "ProofGhostTypo": {} } },
        { "id": "b", "components": { "proofghost3d": {} } }
      ]
    })";
    World w;
    LoadReport r = load_scene(w, Json::parse(text), "levels/one.scene.json");
    reg.unmark_unavailable("ProofGhost3D");
    CHECK(!r.ok());
    CHECK(w.entity_count() == 3);  // everything else still loaded
    const std::string doc(FeatureSet::doc(Feature::Mesh3D));
    CHECK(has_message(
        r, kErr,
        "levels/one.scene.json#/entities/1/components/ProofGhost3D: ProofGhost3D is not in this player: the "
        "'playable' profile has no " +
            doc));
    CHECK(has_message(r, kErr,
                      "Export with the full web player (platform web) or remove it from "
                      "levels/one.scene.json#/entities/1/components/ProofGhost3D"));
    // The case-insensitive spelling is the same error, with the registered name.
    CHECK(has_message(r, kErr, "#/entities/2/components/proofghost3d: ProofGhost3D is not in this player"));
    // No "did you mean" for an unavailable name (it would suggest a component that does the same in the full player)...
    for (const auto& m : r.messages)
        if (m.message.find("is not in this player") != std::string::npos)
            CHECK(m.hint.find("Did you mean") == std::string::npos);
    // ...and an unknown name that is not recorded keeps the usual error.
    CHECK(has_message(r, kErr, "#/entities/1/components/ProofGhostTypo: Unknown component 'ProofGhostTypo'"));
    // Once unmarked, the name is just unknown.
    World w2;
    LoadReport r2 = load_scene(w2, Json::parse(text), "levels/one.scene.json");
    CHECK(has_message(r2, kErr, "Unknown component 'ProofGhost3D'"));
}
