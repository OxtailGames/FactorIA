// Vehicles driving through the whole engine (docs/VEHICLES.md): the numbers a car must give whatever the solver does inside
// (a spring's sag, v^2/(2 mu g), wheelbase/tan(delta)...), the gearbox, the events, the script facade and the commands.
#include <doctest.h>

#include <algorithm>
#include <array>
#include <chrono>
#include <cmath>
#include <cstdio>
#include <filesystem>
#include <fstream>
#include <string>
#include <vector>

#include "fa/core/features.h"
#include "fa/core/fs.h"
#include "fa/core/hash.h"
#include "fa/physics/physics.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/internal/engine_impl.h"
#include "fa/runtime/vehicle_presets.h"
#include "fa/scene/components.h"
#include "fa/scene/serialize.h"
#include "fa/scene/vehicle.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

constexpr float kGravity = 9.81f;
constexpr float kHalfTurn = 3.14159265f;

const char* kDriveProject = R"({
  "format": "factoria.project/1", "name": "Drive Test", "id": "com.example.drive", "mainScene": "scenes/main.scene.json",
  "display": { "width": 320, "height": 180, "scaleMode": "pixelPerfect" }, "physics": { "fixedHz": 60, "pixelsPerMeter": 100 }
})";

Json vec(double x, double y, double z) { return Json::array({x, y, z}); }

// A vehicle of a preset as a scene node: the chassis at ground level under its middle, one box from the clearance to the
// roof, and a Wheel child per wheel ("<id>_0" front left, "<id>_1" front right, "<id>_2"...), each at rest on the ground.
struct Car {
    std::string id = "car";
    std::string preset = "cityCar";
    Vec3 position{};
    Vec3 rotation{};
    Json vehicle = Json::object();  // Vehicle fields over the preset's
    Json wheel = Json::object();    // Wheel fields over the preset's, on every wheel
    Json body = Json::object();     // RigidBody3D fields over mass and centre of mass
    float comHeight = 0.0f;         // above the ground; 0 = the preset's
    float frontWeight = 0.0f;       // share of the weight on the front axle; 0 = the preset's
    float scale = 1.0f;
    std::string script;
};

Json car_node(const Car& car) {
    const VehiclePreset* preset = find_vehicle_preset(car.preset);
    REQUIRE(preset != nullptr);
    const VehicleTuning tuning = vehicle_tuning(*preset, *find_vehicle_feel("balanced"), 1.0, 1.0);
    const double low = preset->clearance, high = preset->size.y;
    const double middle = 0.5 * (low + high);
    const double front = preset->axles.front();
    double rear = 0.0;
    for (std::size_t i = 1; i < preset->axles.size(); ++i) rear += preset->axles[i];
    rear /= static_cast<double>(preset->axles.size() - 1);
    const double weight = car.frontWeight > 0.0f ? car.frontWeight : preset->frontWeight;
    const double height = car.comHeight > 0.0f ? car.comHeight : preset->comHeight;

    Json vehicle = tuning.vehicle;
    // These cases measure the car without the feel's driving aids ("vehicle aids: ..." below measure those).
    vehicle.update(Json::parse(
        R"({"abs":0,"tractionControl":0,"stability":0,"steerAssist":0,"airControl":0,"steerRise":0,"steerFall":0})"));
    vehicle.update(car.vehicle);
    Json body = Json::object({{"type", "dynamic"},
                              {"mass", preset->mass},
                              {"linearDamping", 0},
                              {"angularDamping", 0},
                              {"centerOfMass", vec(0, height - middle, front * weight + rear * (1.0 - weight))}});
    body.update(car.body);
    Json components =
        Json::object({{"Transform", Json::object({{"position", vec(car.position.x, car.position.y, car.position.z)},
                                                  {"rotation", vec(car.rotation.x, car.rotation.y, car.rotation.z)},
                                                  {"scale", vec(car.scale, car.scale, car.scale)}})},
                      {"RigidBody3D", body},
                      {"Collider3D", Json::object({{"shape", "box"},
                                                   {"size", vec(preset->size.x, high - low, preset->size.z)},
                                                   {"offset", vec(0, middle, 0)}})},
                      {"Vehicle", vehicle}});
    if (!car.script.empty()) components["Script"] = Json::object({{"path", car.script}});

    Json children = Json::array();
    int n = 0;
    for (std::size_t axle = 0; axle < preset->axles.size(); ++axle) {
        const int sides = preset->track > 0.0f ? 2 : 1;
        for (int side = 0; side < sides; ++side, ++n) {
            Json wheel = axle == 0 ? tuning.front : tuning.rear;
            wheel["radius"] = preset->wheelRadius;
            wheel["width"] = axle > 0 && preset->rearWheelWidth > 0.0f ? preset->rearWheelWidth : preset->wheelWidth;
            wheel.update(car.wheel);
            const double x = sides == 2 ? (side == 0 ? -0.5 : 0.5) * preset->track : 0.0;
            children.push_back(Json::object(
                {{"id", car.id + "_" + std::to_string(n)},
                 {"components", Json::object({{"Transform", Json::object({{"position", vec(x, preset->wheelRadius,
                                                                                           preset->axles[axle])}})},
                                              {"Wheel", wheel}})}}));
        }
    }
    return Json::object({{"id", car.id}, {"components", components}, {"children", children}});
}

// A flat static box 40 km wide whose top passes through the origin, tilted `slope` degrees so that -Z is uphill.
Json ground_node(float slope = 0.0f, const std::string& surface = {}) {
    const double a = slope * kHalfTurn / 180.0;
    Json collider = Json::object({{"shape", "box"}, {"size", vec(40000, 1, 40000)}});
    if (!surface.empty()) collider["surface"] = surface;
    return Json::object(
        {{"id", "ground"},
         {"components",
          Json::object({{"Transform", Json::object({{"position", vec(0, -0.5 * std::cos(a), -0.5 * std::sin(a))},
                                                    {"rotation", vec(slope, 0, 0)}})},
                        {"Collider3D", collider}})}});
}

std::string scene_text(const std::vector<Json>& entities) {
    Json list = Json::array();
    for (const Json& e : entities) list.push_back(e);
    return Json::object({{"format", "factoria.scene/1"},
                         {"settings", Json::object({{"gravity3D", vec(0, -kGravity, 0)}})},
                         {"entities", list}})
        .dump();
}

struct DriveProject {
    stdfs::path dir = fs::make_temp_dir("fa_vehicle_drive").value();
    DriveProject(const std::string& scene, const std::string& project = kDriveProject) {
        put("factoria.json", project);
        put("scenes/main.scene.json", scene);
    }
    ~DriveProject() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    void put(const std::string& rel, const std::string& text) const {
        stdfs::create_directories((dir / rel).parent_path());
        std::ofstream(dir / rel, std::ios::binary) << text;
    }
    EngineConfig config(const std::string& jobThreads = {}) const {
        EngineConfig c;
        c.projectDir = dir.generic_string();
        c.headless = true;
        c.graphics = false;
        c.hotReload = false;
        c.jobThreads = jobThreads;
        return c;
    }
};

// A running engine on a scene of `entities`.
struct Drive {
    DriveProject p;
    Engine e;
    explicit Drive(const std::vector<Json>& entities, const std::string& jobThreads = {},
                   const std::string& project = kDriveProject, const std::string& script = {})
        : p(scene_text(entities), project) {
        if (!script.empty()) p.put("drive.js", script);
        std::string err;
        REQUIRE_MESSAGE(e.init(p.config(jobThreads), nullptr, &err), err);
    }
    ~Drive() { e.shutdown(); }

    World& world() { return e.world(); }
    Entity find(const std::string& id) {
        const Entity x = world().find_by_id(id);
        REQUIRE_MESSAGE(world().alive(x), id);
        return x;
    }
    Vehicle& car(const std::string& id = "car") { return *world().get<Vehicle>(find(id)); }
    Wheel& wheel(int n, const std::string& id = "car") {
        return *world().get<Wheel>(find(id + "_" + std::to_string(n)));
    }
    Transform& transform(const std::string& id = "car") { return *world().get<Transform>(find(id)); }
    RigidBody3D& body(const std::string& id = "car") { return *world().get<RigidBody3D>(find(id)); }
    Vec3 pos(const std::string& id = "car") { return world().world_matrix(find(id)).translation(); }
    Vec3 up(const std::string& id = "car") {
        const Mat4 m = world().world_matrix(find(id));
        return normalize(m.transform_point({0, 1, 0}) - m.transform_point({0, 0, 0}));
    }
    float speed(const std::string& id = "car") { return car(id).speed; }
    float ground_speed(const std::string& id = "car") {
        const Vec3 v = body(id).velocity;
        return std::sqrt(v.x * v.x + v.z * v.z);
    }
    bool asleep(const std::string& id = "car") { return e.physics().sleeping3d(find(id)); }
    void step(int frames = 1) { e.step(frames); }
    void seconds(float s) { e.step(static_cast<int>(s * 60.0f + 0.5f)); }
    Json call(const char* name, Json args) {
        auto r = e.commands().call(name, std::move(args));
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        return r.result;
    }
    std::string fail(const char* name, Json args) {
        auto r = e.commands().call(name, std::move(args));
        REQUIRE_FALSE(r.ok);
        return r.error.dump();
    }
    std::string hash() { return call("game.state_hash", Json::object())["hash"].get<std::string>(); }
};

bool mentions(const Json& list, const std::string& what) {
    for (const Json& s : list)
        if (s.get<std::string>().find(what) != std::string::npos) return true;
    return false;
}

// A tyre with the same friction `mu` at any slip past a small one: what the textbook formulas assume.
Json flat_tyre(float mu) {
    return Json::object(
        {{"tyreCurve", Json::object({{"longitudinal", Json::array({Json::array({0.08, mu}), Json::array({1.0, mu})})},
                                     {"lateral", Json::array({Json::array({6.0, mu}), Json::array({90.0, mu})})},
                                     {"loadSensitivity", 0}})}});
}

}  // namespace

TEST_CASE("vehicle: a parked car rests where it was authored, carries its weight by its centre of mass and sleeps") {
    Car spec;
    spec.frontWeight = 0.65f;
    Drive d({ground_node(), car_node(spec)});
    d.seconds(4.0f);
    const float mass = 1150.0f;
    // A spring of frequency f sags g / (2 pi f)^2 under its own corner: m g / (4 k) for a car with equal corners.
    const float f = d.wheel(0).suspensionFrequency;
    const float sag = kGravity / (4.0f * kHalfTurn * kHalfTurn * f * f);
    for (int i = 0; i < 4; ++i) {
        CHECK(d.wheel(i).grounded);
        CHECK(d.wheel(i).surface == "asphalt");
        CHECK(d.wheel(i).compression == doctest::Approx(sag).epsilon(0.03));
    }
    CHECK(std::fabs(d.pos().y) < 0.005f);
    const float front = d.wheel(0).load + d.wheel(1).load, rear = d.wheel(2).load + d.wheel(3).load;
    CHECK(front + rear == doctest::Approx(mass * kGravity).epsilon(0.02));
    CHECK(front / (front + rear) == doctest::Approx(0.65f).epsilon(0.02));
    CHECK(d.asleep());
    const Vec3 at = d.pos();
    d.seconds(5.0f);
    CHECK(d.asleep());
    CHECK(length(d.pos() - at) < 1e-4f);
    // Nothing moves it, and vehicle.info says what would.
    const Json info = d.call("vehicle.info", {{"entity", "car"}});
    CHECK(info["sleeping"].get<bool>());
    CHECK_FALSE(info["moving"].get<bool>());
    CHECK(mentions(info["why"], "no throttle"));
    CHECK(mentions(info["why"], "asleep"));
    CHECK(info["wheels"].size() == 4);
    CHECK(info["grounded"] == 4);
    CHECK(d.call("vehicle.info", Json::object())["vehicles"].size() == 1);
    // Any input wakes it.
    d.call("vehicle.set", {{"entity", "car"}, {"throttle", 1}});
    d.seconds(1.0f);
    CHECK_FALSE(d.asleep());
    CHECK(d.speed() > 1.0f);
}

TEST_CASE("vehicle: the body bounces at the suspension's frequency and dies away as its damping says") {
    Car spec;
    spec.wheel =
        Json::object({{"suspensionFrequency", 1.5}, {"bumpDamping", 0.1}, {"reboundDamping", 0.1}, {"antiRoll", 0}});
    spec.position = {0, 0.04f, 0};
    spec.frontWeight = 0.5f;  // equal corners: it heaves without pitching
    Drive d({ground_node(), car_node(spec)});
    std::vector<float> y;
    for (int i = 0; i < 150; ++i) {
        d.step();
        y.push_back(d.pos().y);
    }
    // The troughs: one a damped period apart, each exp(-2 pi z / sqrt(1 - z^2)) of the one before.
    std::vector<std::size_t> troughs;
    for (std::size_t i = 1; i + 1 < y.size(); ++i)
        if (y[i] < y[i - 1] && y[i] <= y[i + 1] && y[i] < -0.002f) troughs.push_back(i);
    REQUIRE(troughs.size() >= 2);
    const float period = static_cast<float>(troughs[1] - troughs[0]) / 60.0f;
    CHECK(period == doctest::Approx(1.0f / (1.5f * std::sqrt(1.0f - 0.01f))).epsilon(0.05));
    CHECK(y[troughs[1]] / y[troughs[0]] ==
          doctest::Approx(std::exp(-2.0f * kHalfTurn * 0.1f / std::sqrt(0.99f))).epsilon(0.15));
}

TEST_CASE("vehicle: the engine turns at wheel speed x gear x final drive") {
    Car spec;
    Drive d({ground_node(), car_node(spec)});
    d.seconds(1.0f);
    d.car().throttle = 1.0f;
    d.seconds(6.0f);
    d.car().throttle = 0.15f;  // little torque: the tyres roll without slipping
    d.seconds(1.5f);
    const Vehicle& v = d.car();
    REQUIRE(v.currentGear >= 2);
    const std::vector<float> gears = vehicle_gear_ratios(v);
    const float ratio = gears[static_cast<std::size_t>(v.currentGear - 1)] * v.finalDrive;
    CHECK(v.clutchEngagement == doctest::Approx(1.0f));
    CHECK(v.rpm == doctest::Approx(v.speed / d.wheel(0).radius * ratio * 60.0f / (2.0f * kHalfTurn)).epsilon(0.03));
    CHECK(d.wheel(0).angularSpeed == doctest::Approx(v.speed / d.wheel(0).radius).epsilon(0.03));
}

TEST_CASE("vehicle: locked wheels stop in v^2 / (2 mu g), and braking moves m a h / wheelbase to the front") {
    Car spec;
    spec.vehicle = Json::object({{"dragArea", 0}, {"engineBraking", 0}, {"autoReverse", false}});
    spec.wheel = flat_tyre(0.8f);
    spec.wheel["brakeTorque"] = 8000;
    Drive d({ground_node(), car_node(spec)});
    d.seconds(1.0f);
    d.body().velocity = {0, 0, -25.0f};
    d.step(20);
    const float v0 = d.speed();
    const Vec3 from = d.pos();
    d.car().brake = 1.0f;
    for (int i = 0; i < 600 && d.ground_speed() > 0.05f; ++i) d.step();
    CHECK(d.ground_speed() <= 0.05f);
    CHECK(length(d.pos() - from) == doctest::Approx(v0 * v0 / (2.0f * 0.8f * kGravity)).epsilon(0.05));

    // Gentle braking: the front axle gains what the rear one loses.
    Car gentle;
    gentle.vehicle = spec.vehicle;
    gentle.wheel = flat_tyre(1.0f);
    gentle.wheel["brakeTorque"] = 2000;
    Drive g({ground_node(), car_node(gentle)});
    g.seconds(2.0f);
    const float still = g.wheel(0).load + g.wheel(1).load;
    g.body().velocity = {0, 0, -30.0f};
    g.step(20);
    g.car().brake = 0.4f;
    g.seconds(1.5f);
    const float before = g.speed();
    float front = 0.0f;
    for (int i = 0; i < 60; ++i) {
        g.step();
        front += g.wheel(0).load + g.wheel(1).load;
    }
    front /= 60.0f;
    const float a = (before - g.speed()) / 1.0f;
    CHECK(a > 2.0f);
    CHECK(front - still == doctest::Approx(1150.0f * a * 0.5f / 2.55f).epsilon(0.1));
}

TEST_CASE("vehicle: the handbrake holds a slope under atan(mu) for a minute without creeping, and lets go above it") {
    Car spec;
    spec.wheel = flat_tyre(0.5f);  // atan(0.5) = 26.6 degrees
    spec.wheel["handbrake"] = "yes";
    spec.wheel["handbrakeTorque"] = 20000;
    spec.vehicle = Json::object({{"handbrake", 1}});
    spec.rotation = {20, 0, 0};
    Drive holds({ground_node(20.0f), car_node(spec)});
    holds.seconds(2.0f);
    const Vec3 at = holds.pos();
    const Vec3 up = holds.up();
    float worst = 0.0f;
    for (int s = 0; s < 60; ++s) {
        holds.seconds(1.0f);
        worst = std::max(worst, length(holds.pos() - at));
    }
    CHECK(worst < 0.01f);
    CHECK(length(holds.up() - up) < 0.002f);
    CHECK(holds.ground_speed() < 0.01f);

    spec.rotation = {33, 0, 0};
    Drive slides({ground_node(33.0f), car_node(spec)});
    slides.seconds(3.0f);
    // Downhill is +Z: g (sin - mu cos) = 1.2 m/s^2.
    CHECK(slides.body().velocity.z > 1.5f);
}

TEST_CASE("vehicle: at walking pace the turn's radius is the wheelbase over the tangent of the steering angle") {
    Car spec;
    spec.vehicle = Json::object({{"maxSteerAngle", 20}, {"highSpeedSteerAngle", 20}, {"steerRate", 360}});
    Drive d({ground_node(), car_node(spec)});
    d.seconds(1.0f);
    d.car().steer = 1.0f;
    for (int i = 0; i < 60 * 6; ++i) {
        d.car().throttle = d.speed() < 2.0f ? 0.2f : 0.0f;
        d.step();
    }
    const float yaw = d.body().angularVelocity.y * kHalfTurn / 180.0f;
    CHECK(yaw < 0.0f);  // steer > 0 turns right
    CHECK(d.car().steeringAngle == doctest::Approx(20.0f));
    CHECK(d.wheel(1).steeringAngle > d.wheel(0).steeringAngle);       // Ackermann: the inner wheel turns more
    const float rear = 2.55f / std::tan(20.0f * kHalfTurn / 180.0f);  // radius of the middle of the rear axle
    const float ahead = 1.275f + (1.275f * 0.6f - 1.275f * 0.4f);     // the centre of mass, ahead of the rear axle
    CHECK(d.ground_speed() / std::fabs(yaw) == doctest::Approx(std::sqrt(rear * rear + ahead * ahead)).epsilon(0.05));
}

TEST_CASE("vehicle: it corners below g x track / (2 h) and rolls over above it") {
    Car spec;
    spec.comHeight = 1.2f;  // g x 1.5 / 2.4 = 6.1 m/s^2
    spec.vehicle = Json::object({{"maxSteerAngle", 20}, {"highSpeedSteerAngle", 20}, {"steerRate", 40}});
    spec.wheel = flat_tyre(2.0f);
    spec.wheel["suspensionFrequency"] = 3.0;
    spec.wheel["antiRoll"] = 40000;
    const auto corner = [&](float steer) {
        Drive d({ground_node(), car_node(spec)});
        d.seconds(1.0f);
        d.body().velocity = {0, 0, -15.0f};
        float least = 1.0f;
        for (int i = 0; i < 60 * 5; ++i) {
            d.car().steer = steer;
            d.car().throttle = d.speed() < 15.0f ? 0.6f : 0.0f;
            d.step();
            least = std::min(least, d.up().y);
        }
        return least;
    };
    CHECK(corner(0.08f) > 0.95f);  // about 2.5 m/s^2
    CHECK(corner(0.45f) < 0.5f);   // asks for 13 m/s^2
}

TEST_CASE("vehicle: an open differential leaves a car with one driven wheel in the air; a locked one drives it out") {
    const auto launch = [](const char* differential, float& freeSpin, float& heldSpin) {
        Car spec;
        spec.vehicle = Json::object({{"drive", "rear"}, {"rearDifferential", differential}});
        Json node = car_node(spec);
        node["children"][3]["components"]["Transform"]["position"][1] = 1.3;  // the rear right wheel, out of reach
        Drive d({ground_node(), node});
        d.seconds(2.0f);
        CHECK_FALSE(d.wheel(3).grounded);
        d.car().throttle = 0.3f;  // one rear wheel pushing harder than this turns the car round
        d.seconds(5.0f);
        freeSpin = d.wheel(3).angularSpeed;
        heldSpin = d.wheel(2).angularSpeed;
        return d.ground_speed();
    };
    float freeOpen = 0, heldOpen = 0, freeLocked = 0, heldLocked = 0;
    const float open = launch("open", freeOpen, heldOpen);
    const float locked = launch("locked", freeLocked, heldLocked);
    CHECK(open < 2.0f);
    CHECK(freeOpen > 5.0f * std::max(heldOpen, 1.0f));
    CHECK(locked > 5.0f);
    CHECK(freeLocked == doctest::Approx(heldLocked).epsilon(0.05));
}

TEST_CASE(
    "vehicle: an automatic shifts up, brakes to a stop, backs up with the brake and comes back with the throttle") {
    const std::string script = "import { Behaviour, game, world } from 'factoria';\n"
                               "export default class R extends Behaviour {\n"
                               "  onStart() {\n"
                               "    const car = world.find('car').vehicle;\n"
                               "    const add = (x, y, z) => { const p = this.entity.position; this.entity.position = "
                               "[p.x + x, p.y + y, p.z + z]; };\n"
                               "    car.on('gear', (e) => add(1, 0, e.gear === -1 ? 1 : 0));\n"
                               "    car.on('landed', () => add(0, 1, 0));\n"
                               "  }\n"
                               "}\n";
    Json recorder = Json::object({{"id", "recorder"},
                                  {"components", Json::object({{"Transform", Json::object()},
                                                               {"Script", Json::object({{"path", "drive.js"}})}})}});
    Drive d({ground_node(), car_node(Car{}), recorder}, {}, kDriveProject, script);
    d.seconds(1.0f);
    d.car().throttle = 1.0f;
    int top = 1;
    for (int i = 0; i < 60 * 12; ++i) {
        d.step();
        top = std::max(top, d.car().currentGear);
    }
    CHECK(top >= 3);
    CHECK(d.speed() > 20.0f);
    CHECK(d.transform("recorder").position.x >= 2.0f);  // vehicle.gear reached the script
    d.car().throttle = 0.0f;
    d.car().brake = 1.0f;
    int reversed = 0;
    for (int i = 0; i < 60 * 10 && reversed < 120; ++i) {
        d.step();
        if (d.car().currentGear == -1) ++reversed;
    }
    CHECK(d.car().currentGear == -1);
    CHECK(d.speed() < -1.0f);
    CHECK(d.transform("recorder").position.z == 1.0f);
    d.car().brake = 0.0f;
    d.car().throttle = 1.0f;
    d.seconds(4.0f);
    CHECK(d.car().currentGear >= 1);
    CHECK(d.speed() > 2.0f);
    CHECK(d.transform("recorder").position.y == 0.0f);  // it never left the ground

    // Neutral and a manual gearbox
    d.car().throttle = 1.0f;
    d.car().gear = 0;
    d.seconds(1.0f);
    CHECK(d.car().currentGear == 0);
    const Json info = d.call("vehicle.info", {{"entity", "car"}});
    CHECK(info["gear"] == 0);
}

TEST_CASE(
    "vehicle: a jump lands on its wheels and says so; a car left on its roof says it is upset and can be righted") {
    const std::string script =
        "import { Behaviour, game, world } from 'factoria';\n"
        "export default class R extends Behaviour {\n"
        "  onStart() {\n"
        "    const at = () => this.entity.position;\n"
        "    world.on('vehicle.landed', (e) => { this.entity.position = [e.airTime, at().y + 1, at().z]; });\n"
        "    world.on('vehicle.upset', () => { this.entity.position = [at().x, at().y, at().z + 1]; });\n"
        "  }\n"
        "}\n";
    Json recorder = Json::object({{"id", "recorder"},
                                  {"components", Json::object({{"Transform", Json::object()},
                                                               {"Script", Json::object({{"path", "drive.js"}})}})}});
    Car spec;
    spec.position = {0, 0.8f, 0};  // low enough that it does not bounce back into the air
    Drive d({ground_node(), car_node(spec), recorder}, {}, kDriveProject, script);
    d.body().velocity = {0, 0, -10.0f};
    d.seconds(3.0f);
    CHECK(d.transform("recorder").position.y == 1.0f);
    CHECK(d.transform("recorder").position.x ==
          doctest::Approx(0.38f).epsilon(0.15));  // the wheels hang 8 cm under rest
    CHECK(d.up().y > 0.99f);
    CHECK(std::fabs(d.pos().y) < 0.02f);
    CHECK(d.transform("recorder").position.z == 0.0f);

    d.transform().rotation = {0, 30, 180};
    d.transform().position = {0, 2.0f, -40.0f};
    d.body().velocity = {};
    d.seconds(4.0f);
    CHECK(d.up().y < -0.9f);
    CHECK(d.transform("recorder").position.z == 1.0f);  // once
    d.call("vehicle.set", {{"entity", "car"}, {"upright", true}});
    d.seconds(2.0f);
    CHECK(d.up().y > 0.99f);
    CHECK(d.pos().z == doctest::Approx(-40.0f).epsilon(0.02));
    CHECK(d.ground_speed() < 0.05f);

    d.call("vehicle.set", {{"entity", "car"}, {"position", vec(100, 0.2, 100)}, {"yaw", 90}});
    d.seconds(2.0f);
    CHECK(d.pos().x == doctest::Approx(100.0f).epsilon(0.01));
    CHECK(d.pos().z == doctest::Approx(100.0f).epsilon(0.01));
    d.car().throttle = 1.0f;
    d.seconds(2.0f);
    CHECK(d.pos().x < 97.0f);  // yaw 90 looks along -X
    CHECK(d.pos().z == doctest::Approx(100.0f).epsilon(0.01));
}

TEST_CASE("vehicle: the script facade drives, reads and teleports") {
    const std::string script = "import { Behaviour, game, world } from 'factoria';\n"
                               "export default class Pilot extends Behaviour {\n"
                               "  onStart() { this.t = 0; }\n"
                               "  onFixedUpdate() {\n"
                               "    const car = this.entity.vehicle;\n"
                               "    this.t++;\n"
                               "    if (this.t < 120) { car.throttle = 2; car.steer = -5; return; }\n"
                               "    if (this.t === 120) {\n"
                               "      world.find('out').position = [car.speedKmh, car.throttle * 10 + car.steer, "
                               "car.grounded ? car.currentGear : -9];\n"
                               "      if (car.info().wheels.length !== 4) throw new Error('wheels');\n"
                               "      car.setWheelEnabled('car_0', false);\n"
                               "      car.teleport([50, 0, 50], 0);\n"
                               "      car.throttle = 0; car.steer = 0;\n"
                               "    }\n"
                               "  }\n"
                               "}\n";
    Json out = Json::object({{"id", "out"}, {"components", Json::object({{"Transform", Json::object()}})}});
    Car spec;
    spec.script = "drive.js";
    Drive d({ground_node(), car_node(spec), out}, {}, kDriveProject, script);
    d.seconds(3.0f);
    CHECK(d.transform("out").position.x > 10.0f);
    CHECK(d.transform("out").position.y == doctest::Approx(9.0f));  // clamped to 1 and -1
    CHECK(d.transform("out").position.z >= 1.0f);
    CHECK_FALSE(d.wheel(0).enabled);
    CHECK_FALSE(d.wheel(0).grounded);
    CHECK(d.pos().x == doctest::Approx(50.0f).epsilon(0.02));
}

TEST_CASE("vehicle: braking in a sideways slide does not put an automatic in reverse") {
    Drive d({ground_node(), car_node(Car{})});
    d.seconds(1.0f);
    d.body().velocity = {20.0f, 0.0f, 0.0f};  // the car looks along -Z
    d.car().brake = 1.0f;
    int sliding = 0;
    while (d.ground_speed() > 2.0f && sliding < 600) {
        d.step();
        ++sliding;
        REQUIRE(d.car().currentGear != -1);
    }
    CHECK(sliding > 20);
    CHECK(sliding < 600);
}

TEST_CASE("vehicle: upright keeps the heading under parents turned about different axes") {
    Json car = car_node(Car{});
    Json inner =
        Json::object({{"id", "inner"},
                      {"components", Json::object({{"Transform", Json::object({{"rotation", vec(0, 90, 0)}})}})},
                      {"children", Json::array({car})}});
    Json outer =
        Json::object({{"id", "outer"},
                      {"components", Json::object({{"Transform", Json::object({{"rotation", vec(40, 0, 0)}})}})},
                      {"children", Json::array({inner})}});
    Drive d({ground_node(), outer});
    d.call("vehicle.set", {{"entity", "car"}, {"position", Json::array({0, 1, 0})}, {"yaw", 30}});
    CHECK(d.up().y == doctest::Approx(1.0f).epsilon(0.001));
    const Mat4 m = d.world().world_matrix(d.find("car"));
    const Vec3 forward = m.transform_point({0, 0, -1}) - m.transform_point({0, 0, 0});
    CHECK(forward.x == doctest::Approx(-0.5f).epsilon(0.01));
    CHECK(forward.z == doctest::Approx(-0.866f).epsilon(0.01));
}

TEST_CASE("vehicle: input actions drive it, and vehicle.set says which inputs a device overwrites") {
    Car spec;
    spec.vehicle = Json::object(
        {{"inputActions", Json::object({{"throttle", "gas"}, {"steerLeft", "left"}, {"steerRight", "right"}})}});
    const std::string project = R"({
      "format": "factoria.project/1", "name": "Drive Test", "id": "com.example.drive", "mainScene": "scenes/main.scene.json",
      "physics": { "fixedHz": 60 },
      "input": { "actions": { "gas": ["W"], "left": ["A"], "right": ["D"] } }
    })";
    Drive d({ground_node(), car_node(spec)}, {}, project);
    d.seconds(1.0f);
    d.call("game.input", {{"action", "gas"}, {"down", true}});
    d.seconds(2.0f);
    CHECK(d.car().throttle == 1.0f);
    CHECK(d.speed() > 3.0f);
    const Json set = d.call("vehicle.set", {{"entity", "car"}, {"throttle", 0}, {"brake", 0}});
    CHECK(set["overridden"] == Json::array({"throttle"}));
}

TEST_CASE("vehicle: commands explain what is wrong, and change nothing when they refuse") {
    Json crate = Json::object({{"id", "crate"}, {"components", Json::object({{"Transform", Json::object()}})}});
    Drive d({ground_node(), car_node(Car{}), crate});
    CHECK(d.fail("vehicle.info", {{"entity", "crate"}}).find("car") != std::string::npos);
    CHECK(d.fail("vehicle.set", {{"entity", "car"}, {"wheel", "crate"}, {"enabled", false}}).find("not a wheel") !=
          std::string::npos);
    CHECK(d.fail("vehicle.set", {{"entity", "car"}, {"throttle", 1}, {"wheel", "car_0"}}).find("go together") !=
          std::string::npos);
    CHECK(d.car().throttle == 0.0f);
    CHECK(
        d.fail("vehicle.set", {{"entity", "car"}, {"throttle", 1}, {"position", Json::array({1})}}).find("/position") !=
        std::string::npos);
    CHECK(d.car().throttle == 0.0f);
    CHECK(d.fail("vehicle.set", {{"entity", "car"}, {"yaw", 90}}).find("upright") != std::string::npos);
    const float finalDrive = d.car().finalDrive;
    d.car().finalDrive = 0.0f;
    CHECK(mentions(d.call("vehicle.info", {{"entity", "car"}})["why"], "finalDrive"));
    d.car().finalDrive = finalDrive;

    for (int i = 0; i < 4; ++i) d.wheel(i).driven = WheelRole::No;
    d.car().throttle = 1.0f;
    d.seconds(1.0f);
    CHECK(mentions(d.call("vehicle.info", {{"entity", "car"}})["why"], "no driven wheel"));
    for (int i = 0; i < 4; ++i) d.wheel(i).driven = WheelRole::Auto, d.wheel(i).enabled = false;
    d.step();
    CHECK(mentions(d.call("vehicle.info", {{"entity", "car"}})["why"], "disabled"));
}

TEST_CASE("vehicle: without Physics3D it does not drive and vehicle.info says why") {
    struct Profile {
        Profile() { REQUIRE(set_player_features(FeatureSet::full().without(Feature::Physics3D))); }
        ~Profile() { set_player_features(FeatureSet::full()); }
    } profile;
    Car spec;
    spec.vehicle = Json::object({{"throttle", 1}});
    Drive d({ground_node(), car_node(spec)});
    d.seconds(1.0f);
    CHECK(d.pos().x == 0.0f);
    CHECK(d.pos().z == 0.0f);
    const std::string error = d.fail("vehicle.info", Json::object());
    CHECK(error.find("3D physics") != std::string::npos);
}

TEST_CASE("vehicle: wheel models follow their wheels") {
    Car spec;
    Json node = car_node(spec);
    Json model = Json::object(
        {{"id", "tyre"},
         {"components", Json::object({{"Transform", Json::object({{"position", vec(-0.75, 0.3, -1.275)}})}})}});
    node["children"][0]["components"]["Wheel"]["visual"] = "tyre";
    node["children"].push_back(model);
    Drive d({ground_node(), node});
    d.seconds(2.0f);
    CHECK(d.transform("tyre").position.y == doctest::Approx(0.3f).epsilon(0.02));
    d.car().steer = 1.0f;
    d.car().throttle = 0.3f;
    d.seconds(1.0f);
    CHECK(d.transform("tyre").rotation.y == doctest::Approx(-d.wheel(0).steeringAngle).epsilon(0.01));
    CHECK(d.transform("tyre").rotation.x == doctest::Approx(-d.wheel(0).spinAngle).epsilon(0.01));
    CHECK(d.wheel(0).spinAngle != 0.0f);
    CHECK(d.transform("tyre").position.x == doctest::Approx(-0.75f));
}

TEST_CASE("vehicle: the same state hash with 0, 1 and 8 job threads") {
    const auto run = [](const char* threads) {
        std::vector<Json> entities{ground_node()};
        for (int i = 0; i < 5; ++i) {
            Car spec;
            spec.id = "c" + std::to_string(i);
            spec.preset = i % 2 ? "offRoad" : "sportsCar";
            spec.position = {static_cast<float>(i) * 2.5f, 0, static_cast<float>(i) * 3.0f};
            spec.vehicle = Json::object({{"throttle", 0.8}, {"steer", (i - 2) * 0.2}});
            entities.push_back(car_node(spec));
        }
        Drive d(entities, threads);
        std::vector<std::string> hashes;
        for (int i = 0; i < 18; ++i) {
            d.step(10);
            hashes.push_back(d.hash());
        }
        return hashes;
    };
    const std::vector<std::string> base = run("0");
    CHECK(base.front() != base.back());
    CHECK(run("1") == base);
    CHECK(run("8") == base);
    CHECK(run("0") == base);
}

TEST_CASE("vehicle: a game saved at speed goes on from where it was") {
    Car spec;
    spec.preset = "sportsCar";
    Drive d({ground_node(), car_node(spec)});
    d.seconds(1.0f);
    d.car().throttle = 1.0f;
    for (int i = 0; i < 60 * 15 && d.speed() < 30.0f; ++i) d.step();
    REQUIRE(d.speed() >= 30.0f);
    d.car().steer = 0.1f;
    d.seconds(0.5f);
    const Json saved = save_scene(d.world());
    Drive other({ground_node()});
    REQUIRE(other.e.load_scene_json_now(saved, "saved").empty());
    CHECK(other.car().currentGear == d.car().currentGear);
    CHECK(other.car().rpm == doctest::Approx(d.car().rpm));
    d.seconds(1.0f);
    other.seconds(1.0f);
    CHECK(other.speed() == doctest::Approx(d.speed()).epsilon(0.02));
    CHECK(length(other.pos() - d.pos()) < 0.5f);
    CHECK(other.car().currentGear == d.car().currentGear);
    CHECK(other.up().y > 0.99f);
}

TEST_CASE("vehicle: driving through a floating origin rebase changes nothing") {
    const std::string project = R"({
      "format": "factoria.project/1", "name": "Drive Test", "id": "com.example.drive", "mainScene": "scenes/main.scene.json",
      "physics": { "fixedHz": 60 }, "world": { "floatingOrigin": { "enabled": true, "threshold": 100000, "step": 64 } }
    })";
    Car spec;
    spec.vehicle = Json::object({{"throttle", 0.6}});
    Drive d({ground_node(), car_node(spec)}, {}, project);
    d.seconds(5.0f);
    const float speed = d.speed();
    const float z = d.pos().z;
    REQUIRE(z < -20.0f);
    d.call("world.rebase", {{"entity", "car"}});
    CHECK(std::fabs(d.pos().z) <= 32.0f);
    d.step(30);
    CHECK(d.speed() == doctest::Approx(speed).epsilon(0.08));
    CHECK(d.speed() >= speed);
    CHECK(d.up().y > 0.999f);
    for (int i = 0; i < 4; ++i) CHECK(d.wheel(i).grounded);
}

TEST_CASE("vehicle: a scaled vehicle, a removed wheel, a pooled copy and a destroyed one") {
    Car small;
    small.scale = 0.5f;
    small.body = Json::object({{"mass", 150}});
    Car other;
    other.id = "other";
    other.position = {10, 0, 0};
    Drive d({ground_node(), car_node(small), car_node(other)});
    d.seconds(3.0f);
    CHECK(std::fabs(d.pos().y) < 0.01f);
    for (int i = 0; i < 4; ++i) CHECK(d.wheel(i).grounded);
    d.car().throttle = 0.5f;
    d.seconds(3.0f);
    CHECK(d.speed() > 2.0f);
    CHECK(d.up().y > 0.99f);

    // A wheel destroyed in play: the rest go on carrying what they can.
    d.world().destroy(d.find("other_3"));
    d.seconds(2.0f);
    CHECK(d.call("vehicle.info", {{"entity", "other"}})["wheels"].size() == 3);
    CHECK(d.pos("other").y > -0.3f);
    d.world().destroy(d.find("other"));
    d.seconds(1.0f);
    CHECK(d.call("vehicle.info", Json::object())["vehicles"].size() == 1);
    // An inactive one stands aside and comes back.
    d.world().set_active(d.find("car"), false);
    const Vec3 at = d.pos();
    d.seconds(1.0f);
    CHECK(length(d.pos() - at) < 1e-4f);
    d.world().set_active(d.find("car"), true);
    d.seconds(1.0f);
    CHECK(d.pos().z < at.z);
}

TEST_CASE("vehicle: two instances of a vehicle prefab drive each on its own") {
    Drive d({ground_node()});
    d.p.put("prefabs/car.prefab.json",
            Json::object({{"format", "factoria.prefab/1"}, {"entity", car_node(Car{})}}).dump());
    LoadReport report;
    std::vector<Entity> cars;
    for (int i = 0; i < 2; ++i) {
        const Json at = Json::object(
            {{"id", i == 0 ? "one" : "two"},
             {"components", Json::object({{"Transform", Json::object({{"position", vec(i * 4.0, 0, 0)}})}})}});
        cars.push_back(instantiate_prefab(d.world(), "prefabs/car.prefab.json", kNullEntity, report, at));
    }
    REQUIRE_MESSAGE(report.ok(), report.summary());
    d.world().flush();
    d.seconds(2.0f);
    d.world().get<Vehicle>(cars[1])->throttle = 1.0f;
    d.seconds(2.0f);
    const Json list = d.call("vehicle.info", Json::object())["vehicles"];
    REQUIRE(list.size() == 2);
    for (const Json& info : list) {
        CHECK(info["wheels"].size() == 4);
        CHECK(info["grounded"] == 4);
    }
    CHECK(d.world().world_position(cars[0]).z == doctest::Approx(0.0f));
    CHECK(d.world().world_position(cars[1]).z < -3.0f);

    // Wheels of the same name: each car finds its own.
    Entity second = kNullEntity;
    for (const Entity car : cars)
        for (const Entity child : d.world().children(car))
            if (d.world().get<Wheel>(child)) {
                d.world().info(child).name = "wheel_fl";
                if (car == cars[1]) second = child;
                break;
            }
    REQUIRE(d.world().alive(second));
    d.call("vehicle.set", {{"entity", "two"}, {"wheel", "wheel_fl"}, {"enabled", false}});
    CHECK_FALSE(d.world().get<Wheel>(second)->enabled);
}

TEST_CASE("vehicle: every preset accelerates, brakes, turns without rolling over and parks") {
    std::printf("preset      0-100 s  brake 100-0 m  top km/h  turn radius m  turn km/h  roll deg  parked drift mm\n");
    for (const VehiclePreset& preset : vehicle_presets()) {
        CAPTURE(preset.name);
        const bool bike = preset.track <= 0.0f;  // balance is a later family: straight lines only
        Car spec;
        spec.preset = preset.name;
        Drive d({ground_node(), car_node(spec)});
        d.seconds(3.0f);
        const Vec3 parked = d.pos();
        d.seconds(5.0f);
        const float drift = length(d.pos() - parked) * 1000.0f;
        CHECK(drift < 1.0f);
        CHECK(d.asleep());

        d.car().throttle = 1.0f;
        float zeroTo100 = 0.0f, top = 0.0f;
        for (int i = 1; i <= 60 * 90; ++i) {
            d.step();
            if (zeroTo100 == 0.0f && d.speed() >= 100.0f / 3.6f) zeroTo100 = static_cast<float>(i) / 60.0f;
            top = std::max(top, d.speed());
        }
        CHECK(d.up().y > 0.99f);

        // Braking, from 100 km/h or what it reaches.
        d.car().throttle = 0.0f;
        const float from = std::min(100.0f / 3.6f, 0.9f * top);
        for (int i = 0; i < 60 * 120 && d.speed() > from; ++i) d.step();
        const Vec3 at = d.pos();
        const float v0 = d.speed();
        d.car().brake = 1.0f;
        for (int i = 0; i < 60 * 20 && d.ground_speed() > 0.3f; ++i) d.step();
        const float braking = length(d.pos() - at);
        CHECK(d.ground_speed() <= 0.3f);
        CHECK(braking < v0 * v0 / (2.0f * 0.45f * kGravity));  // at least 0.45 g
        CHECK(braking > v0 * v0 / (2.0f * 1.7f * kGravity));
        CHECK(d.up().y > 0.99f);
        d.car().brake = 0.0f;

        // A turn at up to 40 km/h with half the wheel.
        float radius = 0.0f, roll = 0.0f, turnSpeed = 0.0f;
        if (!bike) {
            d.call("vehicle.set", {{"entity", "car"}, {"position", vec(0, 0.05, 0)}, {"yaw", 0}});
            d.car().gear = 1;
            d.seconds(1.0f);
            float least = 1.0f;
            for (int i = 0; i < 60 * 10; ++i) {
                // Eased in, so a powerful rear drive does not spin its wheels.
                d.car().throttle = clamp(0.1f * (40.0f / 3.6f - d.speed()), 0.0f, 0.45f);
                d.car().steer = 0.5f;
                d.step();
                least = std::min(least, d.up().y);
            }
            const float yaw = std::fabs(d.body().angularVelocity.y) * kHalfTurn / 180.0f;
            radius = yaw > 1e-3f ? d.ground_speed() / yaw : 0.0f;
            turnSpeed = d.ground_speed();
            roll = std::acos(std::min(least, 1.0f)) * 180.0f / kHalfTurn;
            CHECK(roll < 12.0f);
            CHECK(radius > 4.0f);
            CHECK(radius < 80.0f);
        }
        const auto number = [](bool has, float x) {  // "-" where the preset has no such figure
            char text[16] = "-";
            if (has) std::snprintf(text, sizeof text, "%.1f", static_cast<double>(x));
            return std::string(text);
        };
        std::printf("%-10s  %7s  %13.1f  %8.0f  %13s  %9s  %8s  %15.3f\n", preset.name.c_str(),
                    number(zeroTo100 > 0.0f, zeroTo100).c_str(), static_cast<double>(braking),
                    static_cast<double>(top * 3.6f), number(!bike, radius).c_str(),
                    number(!bike, turnSpeed * 3.6f).c_str(), number(!bike, roll).c_str(), static_cast<double>(drift));
        CHECK(top > 14.0f);
    }
}

namespace {

// Where a vehicle points, degrees about +Y from -Z (positive = it turned left).
float heading(Drive& d) {
    const Vec3 f = d.world().world_matrix(d.find("car")).transform_dir({0, 0, -1});
    return std::atan2(-f.x, -f.z) * 180.0f / kHalfTurn;
}

// The angle between where it points and where it goes, degrees.
float sideslip(Drive& d) {
    const Vec3 f = d.world().world_matrix(d.find("car")).transform_dir({0, 0, -1}), v = d.body().velocity;
    const float along = f.x * v.x + f.z * v.z, across = f.x * v.z - f.z * v.x;
    return d.ground_speed() > 1.0f ? std::fabs(std::atan2(across, along)) * 180.0f / kHalfTurn : 0.0f;
}

// Sets a vehicle going straight at `speed` with its wheels already turning.
void launch(Drive& d, float speed) {
    d.body().velocity = {0, 0, -speed};
    for (int i = 0; i < 4; ++i) d.wheel(i).angularSpeed = speed / d.wheel(i).radius;
    d.step(10);
}

struct Stop {
    float distance = 0.0f, slip = 0.0f, turned = 0.0f;
    bool flagged = false;
};

Stop brake_from(const std::string& surface, float speed, float abs, float steer) {
    Car spec;
    spec.vehicle = Json::object({{"abs", abs}, {"autoReverse", false}});
    spec.wheel = Json::object({{"brakeTorque", 6000}});
    Drive d({ground_node(0.0f, surface), car_node(spec)});
    d.seconds(1.0f);
    launch(d, speed);
    const Vec3 from = d.pos();
    const float was = heading(d);
    d.car().brake = 1.0f;
    d.car().steer = steer;
    Stop out;
    for (int i = 0; i < 3600 && d.ground_speed() > 0.5f; ++i) {
        d.step();
        out.flagged = out.flagged || d.car().absActive;
        if (i == 90) out.turned = was - heading(d);
        // The first tenth of a second is the pedal biting; below a few m/s the tyres may lock.
        if (i > 6 && d.ground_speed() > 4.0f)
            for (int w = 0; w < 4; ++w) out.slip = std::max(out.slip, std::fabs(d.wheel(w).slipRatio));
    }
    CHECK(d.ground_speed() <= 0.5f);
    out.distance = length(d.pos() - from);
    return out;
}

}  // namespace

TEST_CASE("vehicle aids: ABS holds the slip, keeps the steering and stops no later than locked wheels") {
    for (const auto& [surface, speed] : {std::pair<const char*, float>{"asphalt", 30.0f}, {"ice", 15.0f}}) {
        CAPTURE(std::string(surface));
        const Stop locked = brake_from(surface, speed, 0.0f, 0.0f), held = brake_from(surface, speed, 1.0f, 0.0f);
        CHECK(locked.slip > 0.9f);
        CHECK_FALSE(locked.flagged);
        CHECK(held.flagged);
        CHECK(held.slip < 0.25f);
        CHECK(held.distance <= locked.distance);
        const Stop ploughs = brake_from(surface, speed, 0.0f, 0.5f), steers = brake_from(surface, speed, 1.0f, 0.5f);
        CHECK(steers.turned > 2.0f);
        CHECK(steers.turned > 3.0f * std::fabs(ploughs.turned));
    }
}

TEST_CASE("vehicle aids: traction control starts a car on a wet or icy road without spinning its wheels") {
    for (const char* surface : {"wetAsphalt", "ice"}) {
        CAPTURE(std::string(surface));
        const auto run = [&](float control) {
            Car spec;
            spec.preset = "sportsCar";
            spec.vehicle = Json::object({{"tractionControl", control}});
            Drive d({ground_node(0.0f, surface), car_node(spec)});
            d.seconds(1.0f);
            const Vec3 from = d.pos();
            d.car().throttle = 1.0f;
            float slip = 0.0f;
            bool flagged = false;
            for (int i = 0; i < 240; ++i) {
                d.step();
                flagged = flagged || d.car().tractionActive;
                if (i > 30)
                    for (int w = 2; w < 4; ++w) slip = std::max(slip, std::fabs(d.wheel(w).slipRatio));
            }
            CHECK(flagged == (control > 0.0f));
            return std::pair<float, float>{length(d.pos() - from), slip};
        };
        const auto spinning = run(0.0f), held = run(1.0f);
        CHECK(spinning.second > 0.5f);
        CHECK(held.second < 0.3f);
        CHECK(held.first >= spinning.first);
    }
}

TEST_CASE("vehicle aids: stability control catches a flick that spins the car without it") {
    const auto run = [](float stability) {
        Car spec;
        spec.preset = "sportsCar";
        spec.vehicle = Json::object({{"stability", stability}});
        Drive d({ground_node(), car_node(spec)});
        d.seconds(1.0f);
        launch(d, 28.0f);
        float worst = 0.0f;
        bool flagged = false;
        const auto drive = [&](float steer, float throttle, int frames) {
            d.car().steer = steer;
            d.car().throttle = throttle;
            for (int i = 0; i < frames; ++i) {
                d.step();
                worst = std::max(worst, sideslip(d));
                flagged = flagged || d.car().stabilityActive;
            }
        };
        drive(1.0f, 0.3f, 40);
        drive(-1.0f, 0.6f, 60);
        drive(0.0f, 0.0f, 150);
        CHECK(flagged == (stability > 0.0f));
        return worst;
    };
    const float spun = run(0.0f), held = run(1.0f), half = run(0.5f);
    CHECK(spun > 60.0f);
    CHECK(held < 20.0f);
    CHECK(half < spun);
}

TEST_CASE("vehicle aids: keys ramp the steering and reach the lock a stick reaches at once") {
    const auto run = [](float steer) {
        Car spec;
        spec.vehicle = Json::object({{"steerRise", 3.5}, {"steerFall", 6}});
        Drive d({ground_node(), car_node(spec)});
        d.seconds(1.0f);
        d.car().steer = steer;
        d.step(6);
        const float early = d.car().steerInput;
        d.seconds(2.0f);
        const float lock = d.car().steeringAngle;
        d.car().steer = 0.0f;
        d.step(5);
        return std::array<float, 4>{early, lock, d.car().steerInput, d.car().steer};
    };
    const auto keys = run(1.0f), stick = run(0.999f);
    CHECK(keys[0] == doctest::Approx(0.35f).epsilon(0.02));
    CHECK(stick[0] == 0.999f);
    CHECK(keys[1] == doctest::Approx(stick[1]).epsilon(0.002));
    CHECK(keys[2] == doctest::Approx(0.5f).epsilon(0.02));
}

TEST_CASE("vehicle aids: the steering aid gives no more lock than the tyres hold and steers into a slide") {
    const auto run = [](float assist) {
        Car spec;
        spec.preset = "sportsCar";
        spec.vehicle = Json::object({{"steerAssist", assist}, {"highSpeedSteerAngle", 30}});
        Drive d({ground_node(), car_node(spec)});
        d.seconds(1.0f);
        launch(d, 30.0f);
        d.car().steer = 1.0f;
        d.seconds(0.5f);
        const float angle = d.wheel(1).steeringAngle, slip = std::fabs(d.wheel(0).slipAngle);
        const bool flagged = d.car().steerAssistActive;
        return std::array<float, 3>{angle, slip, flagged ? 1.0f : 0.0f};
    };
    const auto raw = run(0.0f), aided = run(1.0f);
    CHECK(std::fabs(raw[0]) > 20.0f);
    CHECK(std::fabs(aided[0]) < 0.6f * std::fabs(raw[0]));
    CHECK(aided[1] < raw[1]);
    CHECK(raw[2] == 0.0f);
    CHECK(aided[2] == 1.0f);

    // Sliding to the right with no steering asked: the wheels turn to the right.
    Car spec;
    spec.vehicle = Json::object({{"steerAssist", 1}});
    Drive d({ground_node(0.0f, "ice"), car_node(spec)});
    d.seconds(1.0f);
    d.body().velocity = {8.0f, 0, -15.0f};
    d.step(20);
    CHECK(d.car().steerAssistActive);
    CHECK(d.wheel(0).steeringAngle > 5.0f);
    CHECK(d.call("vehicle.info", {{"entity", "car"}})["aidsActing"]["steerAssist"] == true);
}

TEST_CASE("vehicle aids: in the air the pedals pitch it and the steering turns it, and only with airControl") {
    const auto spin = [](float control, float throttle, float steer) {
        Car spec;
        spec.position = {0, 60.0f, 0};
        spec.vehicle = Json::object({{"airControl", control}});
        Drive d({ground_node(), car_node(spec)});
        d.car().throttle = throttle;
        d.car().steer = steer;
        d.seconds(1.0f);
        CHECK_FALSE(d.wheel(0).grounded);
        return d.body().angularVelocity;
    };
    const Vec3 pitched = spin(1.0f, 1.0f, 0.0f), turned = spin(1.0f, 0.0f, 1.0f), off = spin(0.0f, 1.0f, 1.0f),
               idle = spin(1.0f, 0.0f, 0.0f);
    CHECK(pitched.x < -60.0f);  // the nose goes down
    CHECK(turned.y < -60.0f);   // and to the right
    CHECK(length(off) < 1.0f);
    CHECK(length(idle) < 1.0f);
}

TEST_CASE("vehicle aids: an aid with nothing to do changes nothing, and a bike's steering is left to the bike") {
    const auto run = [](const char* preset, float aids, bool hard) {
        Car spec;
        spec.preset = preset;
        spec.vehicle = Json::object({{"abs", aids},
                                     {"tractionControl", aids},
                                     {"stability", aids},
                                     {"steerAssist", aids},
                                     {"airControl", aids}});
        Drive d({ground_node(), car_node(spec)});
        d.seconds(1.0f);
        std::vector<float> out;
        const auto drive = [&](float throttle, float brake, float steer) {
            d.car().throttle = throttle;
            d.car().brake = brake;
            d.car().steer = steer;
            for (int i = 0; i < 12; ++i) {
                d.step(10);
                const Vec3 p = d.pos(), v = d.body().velocity;
                out.insert(out.end(), {p.x, p.y, p.z, v.x, v.y, v.z, d.wheel(0).angularSpeed});
            }
        };
        if (hard) {
            drive(1, 0, 0);
            drive(0.5f, 0, 0.6f);
            drive(0, 1, -0.3f);
        } else {
            drive(0.15f, 0, 0);
            drive(0.15f, 0, 0.1f);
            drive(0, 0.1f, -0.1f);
        }
        return out;
    };
    CHECK(run("cityCar", 1.0f, false) == run("cityCar", 0.0f, false));
    // The same hard drive with the aids on a bike that uses none of stability or the steering aid.
    const auto bike = [&](float aids) {
        Car spec;
        spec.preset = "motorbike";
        spec.vehicle = Json::object({{"stability", aids}, {"steerAssist", aids}});
        Drive d({ground_node(), car_node(spec)});
        d.seconds(1.0f);
        d.car().throttle = 0.7f;
        d.seconds(3.0f);
        d.car().steer = 0.7f;
        d.seconds(2.0f);
        return d.pos();
    };
    const Vec3 a = bike(1.0f), b = bike(0.0f);
    CHECK(a.x == b.x);
    CHECK(a.z == b.z);
}

// The fields a feel writes, for car_node, which leaves them out.
Json feel_aids(const char* feel) {
    const VehicleTuning tuning = vehicle_tuning(*find_vehicle_preset("cityCar"), *find_vehicle_feel(feel), 1.0, 1.0);
    Json aids = Json::object();
    for (const char* key :
         {"abs", "tractionControl", "stability", "steerAssist", "airControl", "steerRise", "steerFall"})
        if (tuning.vehicle.contains(key)) aids[key] = tuning.vehicle[key];
    return aids;
}

TEST_CASE("vehicle aids: every preset drives, bends and stops with the aids of the balanced feel") {
    for (const VehiclePreset& preset : vehicle_presets()) {
        CAPTURE(preset.name);
        if (preset.track <= 0.0f) continue;  // a bike limits its own steering
        Car spec;
        spec.preset = preset.name;
        spec.vehicle = feel_aids("balanced");
        REQUIRE(spec.vehicle["stability"] == 0.5);
        Drive d({ground_node(), car_node(spec)});
        d.seconds(1.0f);
        d.car().throttle = 1.0f;
        for (int i = 0; i < 60 * 60 && d.speed() < 15.0f; ++i) d.step();
        CHECK(d.speed() >= 15.0f);
        // A steady bend the tyres hold easily: the aids stay out of it.
        d.car().throttle = 0.2f;
        d.car().steer = 0.15f;
        d.seconds(1.5f);
        const float was = heading(d);
        int acting = 0;
        float least = 1.0f;
        for (int i = 0; i < 60; ++i) {
            d.step();
            acting += d.car().stabilityActive ? 1 : 0;
            least = std::min(least, d.up().y);
        }
        CHECK(acting == 0);
        CHECK(std::fabs(heading(d) - was) > 1.0f);
        CHECK(least > 0.97f);
        // A swerve at full lock and a hard stop: upright, not spun, and at rest.
        float worst = 0.0f;
        d.car().steer = 1.0f;
        for (int i = 0; i < 40; ++i) d.step(), worst = std::max(worst, sideslip(d));
        d.car().steer = 0.0f;
        d.car().throttle = 0.0f;
        d.car().brake = 1.0f;
        for (int i = 0; i < 60 * 10 && d.ground_speed() > 0.3f; ++i) {
            d.step();
            if (d.ground_speed() > 4.0f) worst = std::max(worst, sideslip(d));
        }
        CHECK(d.ground_speed() <= 0.3f);
        CHECK(worst < 45.0f);
        CHECK(d.up().y > 0.99f);
    }
}

TEST_CASE("vehicle aids: stability control reads the steering of four steered wheels and of three axles") {
    const auto acting = [](const char* preset, bool allSteer) {
        Car spec;
        spec.preset = preset;
        spec.vehicle = Json::object({{"stability", 1}});
        Json node = car_node(spec);
        if (allSteer)
            for (Json& child : node["children"]) child["components"]["Wheel"]["steered"] = "yes";
        Drive d({ground_node(), node});
        d.seconds(1.0f);
        const int wheels = static_cast<int>(node["children"].size());
        d.body().velocity = {0, 0, -12.0f};
        for (int i = 0; i < wheels; ++i) d.wheel(i).angularSpeed = 12.0f / d.wheel(i).radius;
        d.car().throttle = 0.2f;
        d.car().steer = 0.2f;
        d.seconds(1.5f);
        const float was = heading(d);
        int count = 0;
        for (int i = 0; i < 60; ++i) d.step(), count += d.car().stabilityActive ? 1 : 0;
        CHECK(std::fabs(heading(d) - was) > 3.0f);
        return count;
    };
    CHECK(acting("cityCar", false) == 0);
    CHECK(acting("cityCar", true) == 0);
    CHECK(acting("lorry", false) == 0);
}

TEST_CASE("vehicle aids: the handbrake still turns a car round with the aids on") {
    for (const char* feel : {"balanced", "arcade"}) {
        CAPTURE(std::string(feel));
        Car spec;
        spec.vehicle = feel_aids(feel);
        Drive d({ground_node(), car_node(spec)});
        d.seconds(1.0f);
        launch(d, 16.0f);
        d.car().steer = 0.999f;
        d.car().handbrake = 1.0f;
        float slide = 0.0f;
        for (int i = 0; i < 90; ++i) d.step(), slide = std::max(slide, sideslip(d));
        CHECK(slide > 40.0f);
        CHECK_FALSE(d.car().steerAssistActive);
    }
}

TEST_CASE("vehicle aids: nothing acts on a vehicle that stopped being simulated") {
    Car spec;
    spec.vehicle = Json::object({{"abs", 1}});
    spec.wheel = Json::object({{"brakeTorque", 6000}});
    Drive d({ground_node(), car_node(spec)});
    d.seconds(1.0f);
    launch(d, 25.0f);
    CHECK_FALSE(d.car().absActive);  // no pedal, no ABS
    d.car().brake = 1.0f;
    for (int i = 0; i < 60 && !d.car().absActive; ++i) d.step();
    REQUIRE(d.car().absActive);
    d.world().set_active(d.find("car"), false);
    d.step(2);
    CHECK_FALSE(d.car().absActive);
}

TEST_CASE("vehicle aids: the same state hash with 0, 1 and 8 job threads") {
    const auto run = [](const char* threads) {
        std::vector<Json> entities{ground_node(0.0f, "wetAsphalt")};
        for (int i = 0; i < 4; ++i) {
            Car spec;
            spec.id = "c" + std::to_string(i);
            spec.preset = i % 2 ? "offRoad" : "sportsCar";
            spec.position = {static_cast<float>(i) * 4.0f, 0, 0};
            spec.vehicle = Json::object({{"throttle", 1},
                                         {"abs", 1},
                                         {"tractionControl", 1},
                                         {"stability", 1},
                                         {"steerAssist", 1},
                                         {"steerRise", 3},
                                         {"steerFall", 6}});
            entities.push_back(car_node(spec));
        }
        Drive d(entities, threads);
        std::vector<std::string> hashes;
        for (int i = 0; i < 24; ++i) {
            for (int c = 0; c < 4; ++c) {
                Vehicle& v = d.car("c" + std::to_string(c));
                v.steer = i < 12 ? 0.0f : (i < 16 ? 1.0f : -1.0f);
                v.brake = i > 19 ? 1.0f : 0.0f;
            }
            d.step(10);
            hashes.push_back(d.hash());
        }
        return hashes;
    };
    const std::vector<std::string> base = run("0");
    CHECK(run("1") == base);
    CHECK(run("8") == base);
}

namespace {

// The replay every platform must give bit for bit (engine/physics/tests/test_determinism.cpp holds the same for bodies):
// one city car with its driving aids on that accelerates, leaves a ramp, lands, turns and brakes. A change of the vehicle
// or physics code that moves it on every platform updates this value; a platform that differs on its own is a
// determinism bug.
constexpr const char* kVehicleReplayHash = "cd25a84277f5ed41";

struct VehicleReplay {
    std::string hash;
    int airSteps = 0;  // steps with no wheel on the ground
    float topSpeed = 0.0f;
    float endSpeed = 0.0f;
    float turned = 0.0f;  // how far right of its start line it ended
};

VehicleReplay vehicle_replay() {
    Car spec;
    spec.vehicle = Json::object({{"abs", 1},
                                 {"tractionControl", 0.6},
                                 {"stability", 0.5},
                                 {"steerAssist", 0.5},
                                 {"airControl", 0.6},
                                 {"steerRise", 3.5},
                                 {"steerFall", 6}});
    // A ramp of 8 degrees whose low edge is at the ground, 26 m ahead of the car (-Z is forwards and uphill).
    const Json ramp = Json::object(
        {{"id", "ramp"},
         {"components",
          Json::object({{"Transform", Json::object({{"position", vec(0, 0.3, -30)}, {"rotation", vec(8, 0, 0)}})},
                        {"Collider3D", Json::object({{"shape", "box"}, {"size", vec(8, 0.5, 8)}})}})}});
    Drive d({car_node(spec), ground_node(), ramp});
    Sha256 h;
    const auto feed = [&h](float v) { h.update(&v, sizeof v); };
    const auto feed3 = [&feed](Vec3 v) {
        feed(v.x);
        feed(v.y);
        feed(v.z);
    };
    VehicleReplay out;
    for (int step = 0; step < 660; ++step) {
        Vehicle& v = d.car();
        // The foot is up over the jump: in the air the throttle would pitch the nose down (airControl).
        v.throttle = step < 210 || (step >= 330 && step < 420) ? 1.0f : 0.0f;
        v.steer = step >= 420 && step < 510 ? 1.0f : 0.0f;
        v.brake = step >= 540 && step < 620 ? 1.0f : 0.0f;  // let go before it engages reverse
        d.step();
        bool grounded = false;
        for (int w = 0; w < 4; ++w) grounded = grounded || d.wheel(w).grounded;
        out.airSteps += grounded ? 0 : 1;
        out.topSpeed = std::max(out.topSpeed, d.speed());
        if (step % 10 != 9) continue;
        feed3(d.transform().position);
        feed3(d.transform().rotation);
        feed3(d.body().velocity);
        feed3(d.body().angularVelocity);
        feed(d.car().rpm);
        for (int w = 0; w < 4; ++w) {
            feed(d.wheel(w).angularSpeed);
            feed(d.wheel(w).compression);
        }
    }
    out.hash = h.finish_hex().substr(0, 16);
    out.endSpeed = d.speed();
    out.turned = d.pos().x;
    return out;
}

}  // namespace

TEST_CASE("vehicle replay: a car that drives, jumps, turns and brakes gives the committed hash on every platform") {
    const VehicleReplay replay = vehicle_replay();
    std::printf("FA_VEHICLE_REPLAY_HASH platform=%s hash=%s expected=%s\n", FA_PLATFORM_NAME, replay.hash.c_str(),
                kVehicleReplayHash);
    std::fflush(stdout);
    // The run does what its name says.
    CHECK(replay.airSteps >= 10);
    CHECK(replay.topSpeed > 15.0f);
    CHECK(replay.turned > 3.0f);
    CHECK(std::abs(replay.endSpeed) < replay.topSpeed * 0.25f);
    MESSAGE("air steps " << replay.airSteps << ", top speed " << replay.topSpeed << ", end speed " << replay.endSpeed
                         << ", right " << replay.turned);
    CHECK_MESSAGE(replay.hash == kVehicleReplayHash,
                  "the vehicle replay hash is " << replay.hash << ", expected " << kVehicleReplayHash
                                                << ": if a change of the vehicle or physics code moved every platform, "
                                                   "update it; if only this platform differs, look for a C library "
                                                   "call or floating-point contraction (fa::det)");
}
