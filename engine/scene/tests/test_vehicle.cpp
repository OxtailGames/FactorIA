// M122: the Vehicle and Wheel components (fa/scene/vehicle.h): their defaults make a mid-size car, a scene keeps them
// through a save, and what is wrong in them or between their entities says how to fix it.
#include <doctest.h>

#include <algorithm>
#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/scene/components.h"
#include "fa/scene/serialize.h"
#include "fa/scene/vehicle.h"

using namespace fa;

namespace {

doctest::Approx near_to(double v) { return doctest::Approx(v).epsilon(0.001); }

struct Car {
    Entity body = kNullEntity;
    std::vector<Entity> wheels;
};

// A car at rest on y = 0: the body 0.6 m up, four wheels of radius 0.32 on a 1.6 m track.
Car build_car(World& world) {
    Car car;
    car.body = world.create("car", "car");
    world.get<Transform>(car.body)->position = {0, 0.6f, 0};
    world.add<Vehicle>(car.body);
    world.add<RigidBody3D>(car.body).mass = 1400.0f;
    world.add<Collider3D>(car.body).size = {1.8f, 0.8f, 4.0f};
    const Vec3 at[4] = {{-0.8f, -0.28f, -1.3f}, {0.8f, -0.28f, -1.3f}, {-0.8f, -0.28f, 1.3f}, {0.8f, -0.28f, 1.3f}};
    for (int i = 0; i < 4; ++i) {
        const std::string id = "wheel" + std::to_string(i);
        const Entity w = world.create(id, id);
        world.set_parent(w, car.body);
        world.get<Transform>(w)->position = at[i];
        world.add<Wheel>(w);
        car.wheels.push_back(w);
    }
    return car;
}

std::vector<VehicleSceneProblem> check(const World& world) {
    return vehicle_scene_problems(world, SurfaceTable{}, 1.0f / 60);
}

bool mentions(const std::vector<VehicleSceneProblem>& problems, const std::string& entity, const std::string& text,
              bool error) {
    return std::any_of(problems.begin(), problems.end(), [&](const VehicleSceneProblem& p) {
        return p.entity == entity && p.error == error && p.message.find(text) != std::string::npos && !p.hint.empty();
    });
}

const WorldProblem* at(const std::vector<WorldProblem>& problems, const std::string& pointer) {
    for (const WorldProblem& p : problems)
        if (p.pointer == pointer) return &p;
    return nullptr;
}

}  // namespace

TEST_CASE("vehicle: the defaults are a mid-size car with nothing to report") {
    const Vehicle v;
    const Wheel w;
    CHECK(vehicle_problems(v).empty());
    CHECK(wheel_problems(w).empty());

    const std::vector<Vec2> curve = vehicle_torque_curve(v);
    REQUIRE(curve.size() == 6);
    CHECK(vehicle_curve_at(curve, 3000) == near_to(260));
    // About 130 kW at 5500 rpm.
    CHECK(vehicle_curve_at(curve, 5500) * rpm_to_omega(5500) == near_to(132470));
    const std::vector<float> gears = vehicle_gear_ratios(v);
    REQUIRE(gears.size() == 6);
    const GearboxSettings box = vehicle_gearbox(v, gears);
    CHECK(gear_ratio(box, 1) == near_to(3.6 * 3.7));
    for (std::size_t i = 0; i + 1 < gears.size(); ++i) {
        CHECK(gears[i + 1] < gears[i]);
        CHECK(v.shiftUpRpm * gears[i + 1] / gears[i] > v.shiftDownRpm);
    }
    // Sixth gear at the limiter is past 200 km/h.
    CHECK(rpm_to_omega(v.maxRpm) / gear_ratio(box, 6) * w.radius > 55.0f);
    CHECK(wheel_tyre_curve(w).looseGrip == near_to(1.0));
    CHECK(suspension_step_ratio(w.suspensionFrequency, 1.0f / 60) < 0.1f * kSuspensionStepLimit);
    CHECK(suspension_setup(w.suspensionFrequency, 0, 0, w.suspensionTravel, w.bumpStop, 350).sag <
          w.suspensionTravel - w.bumpStop);

    World world;
    build_car(world);
    CHECK(check(world).empty());
}

TEST_CASE("vehicle: a scene keeps the fields and the state through a save") {
    World world;
    const Car car = build_car(world);
    Vehicle& v = *world.get<Vehicle>(car.body);
    v.throttle = 0.5f;
    v.steer = -0.25f;
    v.gear = -1;
    v.transmission = Transmission::Manual;
    v.drive = DriveLayout::All;
    v.rearDifferential = DifferentialKind::LimitedSlip;
    v.gears = Json::array({4.0, 2.0});
    v.inputActions = Json{{"throttle", "go"}, {"player", 1}};
    v.rpm = 3100.0f;
    v.currentGear = 2;
    v.targetGear = 3;
    v.shiftTimer = 0.125f;
    v.speed = -4.5f;
    Wheel& w = *world.get<Wheel>(car.wheels[1]);
    w.tyre = "sport";
    w.steered = WheelRole::No;
    w.cast = WheelCast::Sphere;
    w.visual = car.wheels[2];
    w.angularSpeed = 12.5f;
    w.compression = 0.09f;
    w.grounded = true;
    w.surface = "gravel";
    world.get<Collider3D>(car.body)->surface = "ice";

    const Json saved = save_scene(world);
    World back;
    const LoadReport report = load_scene(back, saved, "car.scene.json");
    CHECK(report.messages.empty());
    CHECK(save_scene(back).dump() == saved.dump());
    const Entity body = back.find_by_id("car");
    REQUIRE(body != kNullEntity);
    const Vehicle& v2 = *back.get<Vehicle>(body);
    CHECK(v2.gear == -1);
    CHECK(v2.currentGear == 2);
    CHECK(v2.shiftTimer == 0.125f);
    CHECK(v2.speed == -4.5f);
    CHECK(v2.drive == DriveLayout::All);
    const Wheel& w2 = *back.get<Wheel>(back.find_by_id("wheel1"));
    CHECK(w2.visual == back.find_by_id("wheel2"));
    CHECK(w2.surface == "gravel");
    CHECK(w2.grounded);
    CHECK(back.get<Collider3D>(body)->surface == "ice");

    // A patch from a file carries the state; one from a command or a script does not, and changes nothing.
    const TypeInfo& type = World::type_of<Vehicle>();
    CHECK(patch_component(back, body, type, Json{{"rpm", 2500}}, PatchSource::File).ok());
    CHECK(back.get<Vehicle>(body)->rpm == 2500.0f);
    const auto edit = patch_component(back, body, type, Json{{"throttle", 1}, {"rpm", 9000}});
    REQUIRE_FALSE(edit.ok());
    CHECK(edit.error().message.find("Vehicle.rpm' is read-only") != std::string::npos);
    CHECK(back.get<Vehicle>(body)->rpm == 2500.0f);
    CHECK(back.get<Vehicle>(body)->throttle == 0.5f);

    // A read-only field that is not saved is still refused in a file.
    Json edited = saved;
    edited["entities"][0]["components"]["Button"] = Json{{"focused", true}};
    World other;
    const LoadReport refused = load_scene(other, edited, "car.scene.json");
    REQUIRE(refused.messages.size() == 1);
    CHECK(refused.messages[0].message.find("Button.focused' is read-only") != std::string::npos);
}

TEST_CASE("vehicle: a bad list or value says where and how to write it") {
    Vehicle v;
    v.torqueCurve = Json::parse("[[1000, 100], [900, 120]]");
    std::vector<WorldProblem> p = vehicle_problems(v);
    const WorldProblem* found = at(p, "/torqueCurve/1");
    REQUIRE(found);
    CHECK(found->error);
    CHECK(found->message.find("out of order") != std::string::npos);
    CHECK(vehicle_torque_curve(v).size() == 1);

    v = {};
    v.gears = Json::parse("[2.0, 3.0, 1.0]");
    p = vehicle_problems(v);
    found = at(p, "/gears/1");
    REQUIRE(found);
    CHECK_FALSE(found->error);
    CHECK(found->message.find("do not descend") != std::string::npos);

    v = {};
    v.shiftDownRpm = 6000;
    CHECK(at(vehicle_problems(v), "/shiftDownRpm"));
    v = {};
    v.shiftDownRpm = 5000;  // 5800 * 2.1 / 3.6 = 3383: first to second never happens
    REQUIRE(at(vehicle_problems(v), "/shiftDownRpm"));
    CHECK_FALSE(at(vehicle_problems(v), "/shiftDownRpm")->error);
    v.transmission = Transmission::Manual;
    CHECK(vehicle_problems(v).empty());
    v = {};
    v.shiftUpRpm = 7000;
    CHECK(at(vehicle_problems(v), "/shiftUpRpm"));
    v = {};
    v.idleRpm = 7000;
    CHECK(at(vehicle_problems(v), "/maxRpm"));
    v = {};
    v.torqueCurve = Json::array();  // a trailer has no engine
    CHECK(vehicle_problems(v).empty());

    v = {};
    v.inputActions = Json{{"throtle", "go"}, {"brake", 3}, {"player", 9}};
    p = vehicle_problems(v);
    REQUIRE(at(p, "/inputActions/throtle"));
    CHECK(at(p, "/inputActions/throtle")->hint.find("throttle") != std::string::npos);
    CHECK(at(p, "/inputActions/brake"));
    CHECK(at(p, "/inputActions/player"));
    v.inputActions = 4;
    CHECK(at(vehicle_problems(v), "/inputActions"));

    Wheel w;
    w.tyre = "sprot";
    p = wheel_problems(w);
    REQUIRE(at(p, "/tyre"));
    CHECK(at(p, "/tyre")->hint.find("sport") != std::string::npos);
    CHECK_FALSE(wheel_tyre_curve(w).lateral.empty());

    w = {};
    w.tyreCurve = Json::parse(R"({"lateral": [[10, 1.4], [30, 1.0]], "loadSensitivity": 0, "looseGrip": 2})");
    CHECK(wheel_problems(w).empty());
    CHECK(tyre_curve_peak(wheel_tyre_curve(w).lateral) == near_to(10));
    CHECK(tyre_curve_peak(wheel_tyre_curve(w).longitudinal) == near_to(0.1));  // the preset's
    CHECK(wheel_tyre_curve(w).looseGrip == near_to(2));
    w.tyreCurve = Json::parse(R"({"lateral": [[30, 1.0], [10, 1.4]], "longitudinal": [[0.1, 0]], "lod": 1,
                                  "loadSensitivity": 4})");
    p = wheel_problems(w);
    CHECK(at(p, "/tyreCurve/lateral/1"));
    CHECK(at(p, "/tyreCurve/longitudinal"));
    CHECK(at(p, "/tyreCurve/lod"));
    CHECK(at(p, "/tyreCurve/loadSensitivity"));
    w.tyreCurve = Json::array({1});
    CHECK(at(wheel_problems(w), "/tyreCurve"));

    w = {};
    w.suspensionFrequency = 1.0f;  // sags 0.25 m of 0.18
    REQUIRE(at(wheel_problems(w), "/suspensionFrequency"));
    w = {};
    w.bumpStop = 1.0f;
    CHECK(at(wheel_problems(w), "/bumpStop"));
}

TEST_CASE("vehicle: hostile lists are refused without reading past them") {
    Vehicle v;
    for (const char* text : {"{}", "\"fast\"", "[1, 2]", "[[1, 2, 3]]", "[[\"a\", 1]]", "[[-1, 5]]", "[[1, 1e30]]",
                             "[[1, 1], [1, 2]]", "null"}) {
        v.torqueCurve = Json::parse(text);
        CHECK(at(vehicle_problems(v), vehicle_problems(v).front().pointer));
        CHECK(vehicle_torque_curve(v).size() <= 1);
    }
    v = {};
    Json points = Json::array();
    for (int i = 0; i <= kVehicleMaxCurvePoints; ++i) points.push_back(Json::array({i, 1}));
    v.torqueCurve = points;
    CHECK(at(vehicle_problems(v), "/torqueCurve"));
    CHECK(vehicle_torque_curve(v).empty());
    for (const char* text : {"[]", "{}", "[0]", "[-2]", "[\"first\"]", "[1e300]", "null"}) {
        v = {};
        v.gears = Json::parse(text);
        CHECK_FALSE(vehicle_problems(v).empty());
        CHECK(vehicle_gear_ratios(v).empty());
    }
    v = {};
    Json ratios = Json::array();
    for (int i = 0; i <= kVehicleMaxGears; ++i) ratios.push_back(40 - i);
    v.gears = ratios;
    CHECK(at(vehicle_problems(v), "/gears"));
    CHECK(vehicle_gear_ratios(v).empty());
}

TEST_CASE("vehicle: a scene reports what a component has wrong when it loads") {
    World world;
    const Car car = build_car(world);
    world.get<Vehicle>(car.body)->gears = Json::parse("[1, -1]");
    world.get<Wheel>(car.wheels[0])->tyre = "gum";
    World back;
    const LoadReport report = load_scene(back, save_scene(world), "car.scene.json");
    int found = 0;
    for (const LoadMessage& m : report.messages) {
        if (m.pointer.find("/Vehicle/gears/1") != std::string::npos) ++found;
        if (m.pointer.find("/Wheel/tyre") != std::string::npos) ++found;
    }
    CHECK(found == 2);
}

TEST_CASE("vehicle: what is wrong between entities") {
    World world;
    const Car car = build_car(world);

    const Entity stray = world.create("stray", "stray");
    world.add<Wheel>(stray);
    CHECK(mentions(check(world), "stray", "no Vehicle", true));
    CHECK(vehicle_scene_problems(world, SurfaceTable{}, 1.0f / 60, true).empty());  // a prefab may be only a wheel
    world.add<Wheel>(car.body);
    CHECK(mentions(check(world), "car", "same entity", true));
    world.remove<Wheel>(car.body);
    // At any depth below the vehicle it belongs to it.
    const Entity hub = world.create("hub", "hub");
    world.set_parent(hub, car.body);
    world.set_parent(stray, hub);
    world.get<Transform>(stray)->position = {0.8f, -0.28f, 0};
    CHECK(check(world).empty());

    const Entity bare = world.create("bare", "bare");
    world.add<Vehicle>(bare);
    CHECK(mentions(check(world), "bare", "no RigidBody3D", true));
    CHECK(mentions(check(world), "bare", "no wheels", false));
    world.add<RigidBody3D>(bare).type = BodyType::Kinematic;
    CHECK(mentions(check(world), "bare", "not dynamic", true));
    world.destroy(bare);
    world.flush();

    world.get<Wheel>(car.wheels[0])->suspensionFrequency = 10.0f;
    CHECK(mentions(check(world), "wheel0", "too stiff", false));
    CHECK(vehicle_scene_problems(world, SurfaceTable{}, 1.0f / 240).empty());
    world.get<Wheel>(car.wheels[0])->suspensionFrequency = 1.6f;

    world.get<Wheel>(car.wheels[1])->visual = car.body;
    CHECK(mentions(check(world), "wheel1", "the vehicle itself", true));
    world.get<Wheel>(car.wheels[1])->visual = car.wheels[1];
    CHECK(mentions(check(world), "wheel1", "the wheel itself", true));
    world.get<Wheel>(car.wheels[1])->visual = hub;  // an axle group that carries another wheel
    CHECK(mentions(check(world), "wheel1", "'hub'", true));
    world.get<Wheel>(car.wheels[1])->visual = kNullEntity;

    world.get<Vehicle>(car.body)->clutchTorque = 100.0f;
    const WorldProblem* clutch = nullptr;
    const std::vector<WorldProblem> own = vehicle_problems(*world.get<Vehicle>(car.body));
    clutch = at(own, "/clutchTorque");
    REQUIRE(clutch);
    CHECK_FALSE(clutch->error);
    world.get<Vehicle>(car.body)->clutchTorque = 400.0f;

    // 2 m up on a 1.6 m track: rolls over at 0.4 g.
    world.get<Collider3D>(car.body)->offset = {0, 1.4f, 0};
    CHECK(mentions(check(world), "car", "rolls over", false));
    world.get<Collider3D>(car.body)->offset = {0, 0, 0};
    CHECK(check(world).empty());
    // The same with the body's own centre of mass.
    world.get<RigidBody3D>(car.body)->centerOfMass = {0, 1.4f, 0};
    CHECK(mentions(check(world), "car", "rolls over", false));
    world.get<RigidBody3D>(car.body)->centerOfMass = {0, 0, 0};

    world.get<Collider3D>(car.body)->surface = "gravle";
    std::vector<VehicleSceneProblem> p = check(world);
    REQUIRE(mentions(p, "car", "gravle", true));
    CHECK(p.front().hint.find("gravel") != std::string::npos);
    world.get<Collider3D>(car.body)->surface = "";

    const Entity ground = world.create("ground", "ground");
    world.add<Terrain3D>(ground).layers =
        Json::parse(R"([{"albedo": "a.png", "surface": "grass"}, {"albedo": "b.png", "surface": "moss"}])");
    CHECK(mentions(check(world), "ground", "Terrain.layers[1]", true));
    CHECK(vehicle_scene_problems(world, surface_table(Json::parse(R"({"moss": {}})")), 1.0f / 60).empty());
}

TEST_CASE("vehicle: a Terrain layer's surface is a known key and must be a string") {
    Terrain3D t;
    t.layers = Json::parse(R"([{"albedo": "a.png", "surface": "grass"}])");
    CHECK(terrain_problems(t).empty());
    t.layers = Json::parse(R"([{"albedo": "a.png", "surface": 4}])");
    const std::vector<WorldProblem> p = terrain_problems(t);
    REQUIRE(at(p, "/layers/0/surface"));
    CHECK(at(p, "/layers/0/surface")->error);
}

TEST_CASE("vehicle: the engine loops of VehicleEffects say what is wrong with each") {
    VehicleEffects e;
    CHECK(vehicle_effects_problems(e).empty());
    e.engineLoops =
        Json::parse(R"([{"clip": "assets/low.wav", "rpm": 1500}, {"clip": "assets/high.wav", "rpm": 5000}])");
    CHECK(vehicle_effects_problems(e).empty());
    e.engineLoops = Json::parse(R"({"clip": "assets/low.wav"})");
    const std::vector<WorldProblem> notList = vehicle_effects_problems(e);
    REQUIRE(at(notList, "/engineLoops"));
    e.engineLoops = Json::parse(R"([4, {"rpm": 0}, {"clip": "a.wav", "rpm": 900, "volum": 1}, {}, {}])");
    const std::vector<WorldProblem> p = vehicle_effects_problems(e);
    for (const char* pointer : {"/engineLoops", "/engineLoops/0", "/engineLoops/1/clip", "/engineLoops/1/rpm"}) {
        CAPTURE(pointer);
        const WorldProblem* found = at(p, pointer);
        REQUIRE(found);
        CHECK(found->error);
        CHECK_FALSE(found->hint.empty());
    }
    REQUIRE(at(p, "/engineLoops/2/volum"));
    CHECK_FALSE(at(p, "/engineLoops/2/volum")->error);
}
