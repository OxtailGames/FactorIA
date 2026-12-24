// Skid marks, sprays, sound and rumble of the vehicles (fa/runtime/vehicle_feel.h) through the whole engine, with no
// renderer and no sound device. They are presentation: the simulation is the same with and without them.
#include <doctest.h>

#include <algorithm>
#include <cstddef>
#include <cstdint>
#include <filesystem>
#include <fstream>
#include <string>
#include <utility>
#include <vector>

#include "fa/audio/audio.h"
#include "fa/core/fs.h"
#include "fa/platform/input.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/vehicle_presets.h"
#include "fa/scene/components.h"
#include "fa/scene/ground_fx.h"
#include "fa/scene/mesh_store.h"
#include "fa/scene/state_hash.h"
#include "fa/scene/vehicle.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

const char* kProject = R"({
  "format": "factoria.project/1", "name": "Feel Test", "id": "com.example.feel", "mainScene": "scenes/main.scene.json",
  "display": { "width": 320, "height": 180 }, "physics": { "fixedHz": 60 }
})";

Json vec(double x, double y, double z) { return Json::array({x, y, z}); }

// A city car of the preset, resting on the ground, -Z ahead. `effects` null = no VehicleEffects.
Json car_node(const Json& effects, const Json& vehicleFields = Json::object()) {
    const VehiclePreset& preset = *find_vehicle_preset("cityCar");
    const VehicleTuning tuning = vehicle_tuning(preset, *find_vehicle_feel("balanced"), 1.0, 1.0);
    const double low = preset.clearance, high = preset.size.y, middle = 0.5 * (low + high);
    Json vehicle = tuning.vehicle;
    vehicle.update(vehicleFields);
    Json components =
        Json::object({{"Transform", Json::object()},
                      {"RigidBody3D", Json::object({{"type", "dynamic"},
                                                    {"mass", preset.mass},
                                                    {"centerOfMass", vec(0, double(preset.comHeight) - middle, 0)}})},
                      {"Collider3D", Json::object({{"shape", "box"},
                                                   {"size", vec(preset.size.x, high - low, preset.size.z)},
                                                   {"offset", vec(0, middle, 0)}})},
                      {"Vehicle", vehicle}});
    if (!effects.is_null()) components["VehicleEffects"] = effects;
    Json children = Json::array();
    int n = 0;
    for (std::size_t axle = 0; axle < preset.axles.size(); ++axle)
        for (int side = 0; side < 2; ++side, ++n) {
            Json wheel = axle == 0 ? tuning.front : tuning.rear;
            wheel["radius"] = preset.wheelRadius;
            wheel["width"] = preset.wheelWidth;
            const double x = (side == 0 ? -0.5 : 0.5) * preset.track;
            children.push_back(Json::object(
                {{"id", "wheel_" + std::to_string(n)},
                 {"components", Json::object({{"Transform", Json::object({{"position", vec(x, preset.wheelRadius,
                                                                                           preset.axles[axle])}})},
                                              {"Wheel", wheel}})}}));
        }
    return Json::object({{"id", "car"}, {"components", components}, {"children", children}});
}

Json ground_node(bool platform = false) {
    Json components = Json::object({{"Transform", Json::object({{"position", vec(0, -0.5, 0)}})},
                                    {"Collider3D", Json::object({{"shape", "box"}, {"size", vec(2000, 1, 2000)}})}});
    if (platform) components["RigidBody3D"] = Json::object({{"type", "kinematic"}});
    return Json::object({{"id", "ground"}, {"components", components}});
}

// A second of a 16-bit mono tone, enough to be a clip.
std::string wav() {
    std::string b;
    const std::uint32_t n = 22050;
    auto u32 = [&](std::uint32_t v) {
        for (int i = 0; i < 4; ++i) b.push_back(char((v >> (8 * i)) & 0xff));
    };
    auto u16 = [&](std::uint16_t v) {
        b.push_back(char(v & 0xff));
        b.push_back(char(v >> 8));
    };
    b += "RIFF";
    u32(36 + n * 2);
    b += "WAVEfmt ";
    u32(16), u16(1), u16(1), u32(22050), u32(44100), u16(2), u16(16);
    b += "data";
    u32(n * 2);
    for (std::uint32_t i = 0; i < n; ++i) u16(std::uint16_t((i % 100) < 50 ? 2000 : 0xF830));
    return b;
}

Json sounds() {
    return Json::object({{"engineLoops", Json::array({Json::object({{"clip", "assets/low.wav"}, {"rpm", 1500}}),
                                                      Json::object({{"clip", "assets/high.wav"}, {"rpm", 4500}})})},
                         {"squealSound", "assets/squeal.wav"},
                         {"gearSound", "assets/gear.wav"}});
}

struct Game {
    stdfs::path dir = fs::make_temp_dir("fa_vehicle_feel").value();
    Engine e;
    explicit Game(const std::vector<Json>& entities, int skidMarkPoints = -1) {
        Json settings = Json::object({{"gravity3D", vec(0, -9.81, 0)}});
        if (skidMarkPoints >= 0) settings["skidMarkPoints"] = skidMarkPoints;
        Json list = Json::array();
        for (const Json& node : entities) list.push_back(node);
        put("factoria.json", kProject);
        put("scenes/main.scene.json",
            Json::object({{"format", "factoria.scene/1"}, {"settings", settings}, {"entities", list}}).dump());
        for (const char* clip : {"low", "high", "squeal", "gear"}) put("assets/" + std::string(clip) + ".wav", wav());
        EngineConfig c;
        c.projectDir = dir.generic_string();
        c.headless = true;
        c.graphics = false;
        c.hotReload = false;
        std::string err;
        REQUIRE_MESSAGE(e.init(c, nullptr, &err), err);
    }
    ~Game() {
        e.shutdown();
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    void put(const std::string& rel, const std::string& text) const {
        stdfs::create_directories((dir / rel).parent_path());
        std::ofstream(dir / rel, std::ios::binary) << text;
    }
    World& world() { return e.world(); }
    Entity find(const std::string& id) {
        const Entity x = world().find_by_id(id);
        REQUIRE_MESSAGE(world().alive(x), id);
        return x;
    }
    Vehicle& car() { return *world().get<Vehicle>(find("car")); }
    void seconds(float s) { e.step(static_cast<int>(s * 60.0f + 0.5f)); }
    // Up to speed, then the handbrake with the wheel turned: the rear tyres slide.
    void skid() {
        seconds(1.0f);
        car().throttle = 1.0f;
        seconds(4.0f);
        car().throttle = 0.0f;
        car().handbrake = 1.0f;
        car().steer = 0.4f;
        seconds(1.0f);
    }
    std::size_t points() {
        std::size_t n = 0;
        for (const auto& m : world().ground_fx().marks) n += m->points.size();
        return n;
    }
    bool sounding(const std::string& clip) {
        for (const Json& v : e.audio().active_voices())
            if (v.value("path", std::string()) == clip && v.value("volume", 0.0) > 0.01) return true;
        return false;
    }
};

}  // namespace

TEST_CASE("vehicle feel: a parked car leaves no mark, raises no dust and does not rumble") {
    Game g({ground_node(), car_node(sounds(), Json::object({{"inputActions", {{"handbrake", "x"}}}}))});
    g.seconds(4.0f);
    CHECK(g.world().ground_fx().marks.empty());
    CHECK(g.world().ground_fx().sprays.empty());
    CHECK(g.e.input().rumble_requests().empty());
    CHECK(g.sounding("assets/low.wav"));  // the engine idles
    CHECK_FALSE(g.sounding("assets/squeal.wav"));
}

TEST_CASE("vehicle feel: a skid draws hidden mesh strips, squeals and rumbles the driver's pad") {
    Game g({ground_node(), car_node(sounds(), Json::object({{"inputActions", {{"handbrake", "x"}}}}))});
    g.seconds(1.0f);
    const std::size_t meshes = g.world().meshes().ids().size();
    const std::size_t entities = g.world().count<Transform>();
    g.car().throttle = 1.0f;
    g.seconds(4.0f);
    CHECK(g.sounding("assets/high.wav"));
    g.car().throttle = 0.0f;
    g.car().handbrake = 1.0f;  // the field: the action "x" reads nothing
    g.car().steer = 0.4f;
    g.seconds(0.4f);
    CHECK(g.sounding("assets/squeal.wav"));
    g.seconds(0.6f);

    const GroundFx& fx = g.world().ground_fx();
    REQUIRE_FALSE(fx.marks.empty());
    CHECK(g.points() > 8);
    for (const auto& m : fx.marks) {
        if (m->points.size() < 2) continue;
        CHECK(m->surface == "asphalt");
        REQUIRE(g.world().meshes().find(m->mesh) != nullptr);
    }
    CHECK(g.world().meshes().ids().size() == meshes);  // not listed, and no entity of the scene
    CHECK(g.world().count<Transform>() == entities);
    CHECK_FALSE(g.e.input().rumble_requests().empty());
    bool shifted = false;
    for (const AudioEvent& ev : g.e.audio().play_log())
        shifted = shifted || (ev.kind == "play" && ev.path == "assets/gear.wav");
    CHECK(shifted);
}

TEST_CASE("vehicle feel: the marks of a scene are capped, and 0 draws none") {
    {
        Game g({ground_node(), car_node(Json::object())}, 40);
        g.skid();
        CHECK(g.points() > 0);
        CHECK(g.points() <= 40);
    }
    Game g({ground_node(), car_node(Json::object())}, 0);
    g.skid();
    CHECK(g.world().ground_fx().marks.empty());
}

TEST_CASE("vehicle feel: the strips a car finishes share a mesh") {
    Game g({ground_node(), car_node(Json::object())});
    g.seconds(1.0f);
    g.car().throttle = 1.0f;
    g.seconds(4.0f);
    g.car().steer = 0.3f;
    for (int i = 0; i < 12; ++i) {  // dabs of the handbrake
        g.car().handbrake = 1.0f;
        g.car().throttle = 0.0f;
        g.seconds(0.2f);
        g.car().handbrake = 0.0f;
        g.car().throttle = 1.0f;
        g.seconds(0.4f);
    }
    g.world().get<Transform>(g.find("car"))->position.y += 8.0f;
    g.seconds(0.2f);
    std::size_t strips = 0;
    for (const auto& m : g.world().ground_fx().marks) {
        REQUIRE_FALSE(m->points.empty());
        CHECK(m->points.front().first);
        for (const GroundMarkPoint& p : m->points) {
            strips += p.first ? 1 : 0;
            CHECK(length(p.left - p.right) < 1.0f);
        }
        CHECK(g.world().meshes().find(m->mesh) != nullptr);
    }
    MESSAGE(strips, " strips in ", g.world().ground_fx().marks.size(), " meshes");
    CHECK(strips >= 8);
    CHECK(g.world().ground_fx().marks.size() * 3 <= strips);
}

TEST_CASE("vehicle feel: the marks stay on the ground when the world's origin moves") {
    Game g({ground_node(), car_node(Json::object())});
    g.skid();
    const auto& marks = g.world().ground_fx().marks;
    REQUIRE_FALSE(marks.empty());
    const Vec3 mark = marks.front()->origin, car = g.world().get<Transform>(g.find("car"))->position;
    g.world().rebase({256, 0, -512});
    const Vec3 markMoved = marks.front()->origin - mark;
    const Vec3 carMoved = g.world().get<Transform>(g.find("car"))->position - car;
    CHECK(length(markMoved - carMoved) < 0.001f);
    CHECK(markMoved.x == doctest::Approx(-256.0));
}

TEST_CASE("vehicle feel: a car out of earshot takes no voice") {
    const Json camera =
        Json::object({{"id", "cam"},
                      {"components", Json::object({{"Transform", Json::object({{"position", vec(0, 3, 400)}})},
                                                   {"Camera", Json::object({{"projection", "perspective"}})}})}});
    Game g({ground_node(), car_node(sounds()), camera});
    g.seconds(1.0f);
    CHECK(g.e.audio().active_voices().empty());
    g.world().get<Transform>(g.find("cam"))->position.z = 10.0f;
    g.seconds(0.5f);
    CHECK(g.sounding("assets/low.wav"));
    g.world().get<Transform>(g.find("cam"))->position.z = 400.0f;
    g.seconds(0.5f);
    CHECK(g.e.audio().active_voices().empty());
}

TEST_CASE("vehicle feel: a mark breaks in the air, fades away, and none is drawn on a moving body") {
    Game g({ground_node(), car_node(Json::object({{"markSeconds", 3.0}}))});
    g.skid();
    REQUIRE_FALSE(g.world().ground_fx().marks.empty());
    g.world().get<Transform>(g.find("car"))->position.y += 8.0f;
    g.seconds(0.2f);
    for (const auto& m : g.world().ground_fx().marks) CHECK_FALSE(m->open);
    g.seconds(8.0f);
    g.car().handbrake = 1.0f;
    CHECK(g.world().ground_fx().marks.empty());

    Game platform({ground_node(true), car_node(Json::object())});
    platform.skid();
    CHECK(platform.world().ground_fx().marks.empty());
}

TEST_CASE("vehicle feel: the simulation is the same with it and without it") {
    const auto run = [](const Json& effects) {
        Game g({ground_node(), car_node(effects, Json::object({{"inputActions", {{"handbrake", "x"}}}}))});
        g.skid();
        g.world().remove<VehicleEffects>(g.find("car"));  // the settings differ, the rest must not
        return world_state_hash(g.world()).hash;
    };
    Json off = Json::object({{"skidMarks", false}, {"dust", false}, {"rumble", false}, {"volume", 0}});
    CHECK(run(sounds()) == run(off));
}

TEST_CASE("vehicle feel: dirt raises dust, budgeted by distance to the camera") {
    Json dirt = ground_node();
    dirt["components"]["Collider3D"]["surface"] = "dirt";
    const auto particles = [&](double cameraZ) {
        const Json camera =
            Json::object({{"id", "cam"},
                          {"components", Json::object({{"Transform", Json::object({{"position", vec(0, 3, cameraZ)}})},
                                                       {"Camera", Json::object({{"projection", "perspective"}})}})}});
        Game g({dirt, car_node(Json::object()), camera});
        g.skid();
        std::size_t n = 0;
        for (const auto& s : g.world().ground_fx().sprays) n += s->state.sim.particles.size();
        return n;
    };
    CHECK(particles(10.0) > 20);
    CHECK(particles(1000.0) == 0);
}
