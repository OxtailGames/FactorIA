// Trailers, articulated lorries and motorbikes through the whole engine (docs/VEHICLES.md, "Trailers" and
// "Motorbikes").
#include <doctest.h>

#include <algorithm>
#include <cmath>
#include <cstdio>
#include <filesystem>
#include <fstream>
#include <string>
#include <utility>
#include <vector>

#include "fa/core/fs.h"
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

const char* kProject = R"({
  "format": "factoria.project/1", "name": "Trailer Test", "id": "com.example.trailer",
  "mainScene": "scenes/main.scene.json",
  "display": { "width": 320, "height": 180, "scaleMode": "pixelPerfect" },
  "physics": { "fixedHz": 60, "pixelsPerMeter": 100 }
})";

Json vec(double x, double y, double z) { return Json::array({x, y, z}); }

Json node(const std::string& id, const Json& components, const Json& children = Json::array()) {
    return Json::object({{"id", id}, {"components", components}, {"children", children}});
}

Json place(double x, double y, double z) { return Json::object({{"position", vec(x, y, z)}}); }

// A child that marks a hitch or a coupling point.
Json point(const std::string& id, const std::string& name, double x, double y, double z) {
    Json n = node(id, Json::object({{"Transform", place(x, y, z)}}));
    n["name"] = name;
    return n;
}

// A vehicle of a preset, at rest on the ground; its wheels are "<id>_0"...; a `hitch` child behind it on request.
struct Car {
    std::string id = "car";
    std::string preset = "cityCar";
    Vec3 position{};
    Vec3 rotation{};
    Json vehicle = Json::object();
    Json wheel = Json::object();
    Json rearWheel = Json::object();
    Json body = Json::object();
    float hitchHeight = 0.0f;  // > 0: a child named `hitch` there, just behind the body
    std::string script;
};

float hitch_z(const Car& car) { return find_vehicle_preset(car.preset)->size.z * 0.5f + 0.1f; }

Json car_node(const Car& car) {
    const VehiclePreset* preset = find_vehicle_preset(car.preset);
    REQUIRE(preset != nullptr);
    const VehicleTuning tuning = vehicle_tuning(*preset, *find_vehicle_feel("balanced"), 1.0, 1.0);
    // One wheel per axle (a motorbike): the box vehicle.create makes, narrow and high enough to lean.
    const bool slim = !(preset->track > 0.0f);
    const double wide = slim ? std::max(2.5 * preset->wheelWidth, 0.2) : preset->size.x;
    const double low = slim ? preset->wheelRadius : preset->clearance, high = preset->size.y,
                 middle = 0.5 * (low + high);
    double rear = 0.0;
    for (std::size_t i = 1; i < preset->axles.size(); ++i) rear += preset->axles[i];
    rear /= static_cast<double>(preset->axles.size() - 1);
    const double weight = preset->frontWeight;

    Json vehicle = tuning.vehicle;
    // These cases measure trailers and bikes without the feel's driving aids (vehicle_assist_tests.cpp measures those).
    vehicle.update(Json::parse(
        R"({"abs":0,"tractionControl":0,"stability":0,"steerAssist":0,"airControl":0,"steerRise":0,"steerFall":0})"));
    vehicle.update(car.vehicle);
    Json body = Json::object(
        {{"type", "dynamic"},
         {"mass", preset->mass},
         {"linearDamping", 0},
         {"angularDamping", 0},
         {"centerOfMass", vec(0, preset->comHeight - middle, preset->axles.front() * weight + rear * (1.0 - weight))}});
    body.update(car.body);
    Json t = place(car.position.x, car.position.y, car.position.z);
    t["rotation"] = vec(car.rotation.x, car.rotation.y, car.rotation.z);
    Json components = Json::object({{"Transform", t},
                                    {"RigidBody3D", body},
                                    {"Collider3D", Json::object({{"shape", "box"},
                                                                 {"size", vec(wide, high - low, preset->size.z)},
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
            wheel["width"] = preset->wheelWidth;
            wheel.update(car.wheel);
            if (axle > 0) wheel.update(car.rearWheel);
            const double x = sides == 2 ? (side == 0 ? -0.5 : 0.5) * preset->track : 0.0;
            children.push_back(node(
                car.id + "_" + std::to_string(n),
                Json::object({{"Transform", place(x, preset->wheelRadius, preset->axles[axle])}, {"Wheel", wheel}})));
        }
    }
    if (car.hitchHeight > 0.0f) children.push_back(point(car.id + "_hitch", "hitch", 0, car.hitchHeight, hitch_z(car)));
    return node(car.id, components, children);
}

// A trailer behind a hitch: a box on `axles` (local z), coupled by a ball joint at its nose (or, without `tractor`,
// only a `coupling` child), its centre of mass just ahead of the middle of its axles so the hitch carries little.
struct Trailer {
    std::string id = "trailer";
    std::string tractor;  // jointed to it from the start; empty = loose
    Vec3 hitch{};         // where its coupling point is, world
    float mass = 1000.0f;
    float length = 4.0f;
    float drawbar = 1.0f;
    std::vector<float> axles{0.4f};
    float track = 1.8f;
    bool twin = false;  // two wheels on each end of an axle
    float radius = 0.32f;
    float brake = 1500.0f;   // Nm per wheel
    float yaw = 0.0f;        // degrees about the coupling point
    float tailHitch = 0.0f;  // > 0: a `hitch` child at this height behind it
    Json wheel = Json::object();
    Json joint = Json::object();
    Json body = Json::object();
};

Json trailer_node(const Trailer& t) {
    const float nose = -0.5f * t.length - t.drawbar;  // the coupling point, local z
    const float a = t.yaw * kPi / 180.0f;
    const Vec3 origin{t.hitch.x - nose * std::sin(a), 0.0f, t.hitch.z - nose * std::cos(a)};
    float axle = 0.0f;
    for (const float z : t.axles) axle += z;
    axle /= static_cast<float>(t.axles.size());
    const float low = t.radius + 0.2f, high = low + 1.0f, middle = 0.5f * (low + high);

    Json body = Json::object({{"type", "dynamic"},
                              {"mass", t.mass},
                              {"linearDamping", 0},
                              {"angularDamping", 0},
                              {"centerOfMass", vec(0, t.radius + 0.45 - middle, axle - 0.15)}});
    body.update(t.body);
    Json transform = place(origin.x, origin.y, origin.z);
    transform["rotation"] = vec(0, t.yaw, 0);
    Json components = Json::object(
        {{"Transform", transform},
         {"RigidBody3D", body},
         {"Collider3D",
          Json::object({{"shape", "box"}, {"size", vec(2.2, 1.0, t.length)}, {"offset", vec(0, middle, 0)}})},
         {"Vehicle", Json::object({{"torqueCurve", Json::array()}, {"dragArea", 0}})}});
    Json children = Json::array();
    int n = 0;
    const int perSide = t.twin ? 2 : 1;
    for (const float z : t.axles)
        for (int side = -1; side <= 1; side += 2)
            for (int i = 0; i < perSide; ++i, ++n) {
                Json wheel = Json::object({{"radius", t.radius},
                                           {"suspensionFrequency", 2.0},
                                           {"brakeTorque", t.brake},
                                           {"handbrakeTorque", std::max(t.brake, 1500.0f)}});
                wheel.update(t.wheel);
                const double x = side * (0.5 * t.track + 0.25 * i);
                children.push_back(node(t.id + "_" + std::to_string(n),
                                        Json::object({{"Transform", place(x, t.radius, z)}, {"Wheel", wheel}})));
            }
    if (t.tractor.empty()) {
        children.push_back(point(t.id + "_coupling", "coupling", 0, t.hitch.y, nose));
    } else {
        Json joint = Json::object({{"type", "ball"},
                                   {"connected", t.tractor},
                                   {"anchor", vec(0, t.hitch.y, nose)},
                                   {"axis", vec(0, 0, -1)},
                                   {"swingAxis", vec(0, 1, 0)},
                                   {"swingLimit", 100},
                                   {"swingLimit2", 30},
                                   {"twistLowerLimit", -20},
                                   {"twistUpperLimit", 20}});
        joint.update(t.joint);
        components["Joint3D"] = joint;
    }
    if (t.tailHitch > 0.0f) children.push_back(point(t.id + "_hitch", "hitch", 0, t.tailHitch, 0.5f * t.length + 0.1f));
    return node(t.id, components, children);
}

// Where a trailer behind `car` has its coupling point.
Vec3 behind(const Car& car) { return {car.position.x, car.hitchHeight, car.position.z + hitch_z(car)}; }

Json ground_node(float slope = 0.0f, const std::string& surface = {}) {
    const double a = slope * kPi / 180.0;
    Json collider = Json::object({{"shape", "box"}, {"size", vec(40000, 1, 40000)}});
    if (!surface.empty()) collider["surface"] = surface;
    Json t = place(0, -0.5 * std::cos(a), -0.5 * std::sin(a));
    t["rotation"] = vec(slope, 0, 0);
    return node("ground", Json::object({{"Transform", t}, {"Collider3D", collider}}));
}

std::string scene_text(const std::vector<Json>& entities) {
    Json list = Json::array();
    for (const Json& e : entities) list.push_back(e);
    return Json::object({{"format", "factoria.scene/1"},
                         {"settings", Json::object({{"gravity3D", vec(0, -kGravity, 0)}})},
                         {"entities", list}})
        .dump();
}

struct Project {
    stdfs::path dir = fs::make_temp_dir("fa_vehicle_trailer").value();
    explicit Project(const std::string& scene) {
        put("factoria.json", kProject);
        put("scenes/main.scene.json", scene);
    }
    ~Project() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    void put(const std::string& rel, const std::string& text) const {
        stdfs::create_directories((dir / rel).parent_path());
        std::ofstream(dir / rel, std::ios::binary) << text;
    }
    EngineConfig config(const std::string& jobThreads) const {
        EngineConfig c;
        c.projectDir = dir.generic_string();
        c.headless = true;
        c.graphics = false;
        c.hotReload = false;
        c.jobThreads = jobThreads;
        return c;
    }
};

struct Sim {
    Project p;
    Engine e;
    explicit Sim(const std::vector<Json>& entities, const std::string& jobThreads = {}, const std::string& script = {})
        : p(scene_text(entities)) {
        if (!script.empty()) p.put("drive.js", script);
        std::string err;
        REQUIRE_MESSAGE(e.init(p.config(jobThreads), nullptr, &err), err);
    }
    ~Sim() { e.shutdown(); }

    World& world() { return e.world(); }
    Entity find(const std::string& id) {
        const Entity x = world().find_by_id(id);
        REQUIRE_MESSAGE(world().alive(x), id);
        return x;
    }
    Vehicle& car(const std::string& id = "car") { return *world().get<Vehicle>(find(id)); }
    Wheel& wheel(const std::string& id, int n) { return *world().get<Wheel>(find(id + "_" + std::to_string(n))); }
    RigidBody3D& body(const std::string& id = "car") { return *world().get<RigidBody3D>(find(id)); }
    Joint3D& joint(const std::string& id = "trailer") { return *world().get<Joint3D>(find(id)); }
    Vec3 pos(const std::string& id = "car") { return world().world_matrix(find(id)).translation(); }
    Vec3 to_world(const std::string& id, Vec3 local) { return world().world_matrix(find(id)).transform_point(local); }
    Vec3 axis(const std::string& id, Vec3 local) {
        return normalize(world().world_matrix(find(id)).transform_dir(local));
    }
    Vec3 up(const std::string& id = "car") { return axis(id, {0, 1, 0}); }
    // Metres between a trailer's coupling point and the hitch of what it is jointed to.
    float gap(const std::string& id = "trailer") {
        const Joint3D& j = joint(id);
        return length(pos(world().id_of(j.connected) + "_hitch") - to_world(id, j.anchor));
    }
    // Degrees between the headings of two vehicles.
    float angle(const std::string& a, const std::string& b) {
        Vec3 x = axis(a, {0, 0, -1}), y = axis(b, {0, 0, -1});
        x.y = y.y = 0.0f;
        return std::acos(std::clamp(dot(normalize(x), normalize(y)), -1.0f, 1.0f)) * 180.0f / kPi;
    }
    // Degrees a two-wheeler leans, positive to its right.
    float lean() {
        const Vec3 u = up();
        Vec3 f = axis("car", {0, 0, -1});
        f.y = 0.0f;
        const Vec3 right = cross(normalize(f), Vec3{0, 1, 0});
        return std::atan2(dot(u, right), u.y) * 180.0f / kPi;
    }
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
    // Every body of `ids` rolls at `speed` towards -Z.
    void roll(const std::vector<std::string>& ids, float speed) {
        for (const std::string& id : ids) e.physics().set_velocity(world(), find(id), {0, 0, -speed});
    }
};

Car lorry_spec() {
    Car c;
    c.id = "lorry";
    c.preset = "lorry";
    c.hitchHeight = 0.95f;
    return c;
}

Trailer semi(const std::string& id, const std::string& tractor, Vec3 hitch) {
    Trailer t;
    t.id = id;
    t.tractor = tractor;
    t.hitch = hitch;
    t.mass = 8000.0f;
    t.length = 6.0f;
    t.axles = {0.6f, 1.9f};
    t.track = 2.05f;
    t.radius = 0.52f;
    t.brake = 7000.0f;
    return t;
}

// Speed lost per second, m/s^2, by a lorry and what it pulls, rolling in neutral from 15 m/s.
float coasting_loss(int trailers) {
    Car lorry = lorry_spec();
    lorry.vehicle = Json::object({{"gear", 0}, {"autoReverse", false}, {"dragArea", 0}});
    std::vector<Json> scene{ground_node(), car_node(lorry)};
    std::vector<std::string> ids{"lorry"};
    Vec3 hitch = behind(lorry);
    for (int i = 0; i < trailers; ++i) {
        Trailer t = semi("trailer" + std::to_string(i), ids.back(), hitch);
        t.tailHitch = i + 1 < trailers ? 0.95f : 0.0f;
        scene.push_back(trailer_node(t));
        ids.push_back(t.id);
        hitch.z += t.drawbar + t.length + 0.1f;
    }
    Sim s(scene);
    s.seconds(1.0f);
    s.roll(ids, 15.0f);
    s.seconds(1.0f);
    const float from = s.car("lorry").speed;
    s.seconds(5.0f);
    const float loss = (from - s.car("lorry").speed) / 5.0f;
    for (std::size_t i = 1; i < ids.size(); ++i) {
        CHECK(s.gap(ids[i]) < 0.05f);
        CHECK(s.angle(ids[i], "lorry") < 1.0f);
    }
    return loss;
}

}  // namespace

TEST_CASE("vehicle trailer: a lorry with one or two trailers coasting loses only the rolling resistance") {
    const float rolling = 0.012f * kGravity;  // asphalt
    const float alone = coasting_loss(0), one = coasting_loss(1), two = coasting_loss(2);
    std::printf("[trailer] coasting loss m/s^2: alone %.4f one %.4f two %.4f (rolling %.4f)\n", alone, one, two,
                rolling);
    CHECK(alone == doctest::Approx(rolling).epsilon(0.1));
    CHECK(one == doctest::Approx(rolling).epsilon(0.1));
    CHECK(two == doctest::Approx(rolling).epsilon(0.1));
}

TEST_CASE("vehicle trailer: without an engine it takes the brakes of what pulls it, through every coupling") {
    const auto stop = [](float trailerBrake) {
        const Car lorry = lorry_spec();
        Trailer first = semi("trailer", "lorry", behind(lorry));
        first.brake = trailerBrake;
        first.tailHitch = 0.95f;
        Vec3 hitch = behind(lorry);
        hitch.z += first.drawbar + first.length + 0.1f;
        Trailer second = semi("second", "trailer", hitch);
        second.brake = trailerBrake;
        Sim s({ground_node(), car_node(lorry), trailer_node(first), trailer_node(second)});
        s.seconds(1.0f);
        s.roll({"lorry", "trailer", "second"}, 15.0f);
        s.seconds(0.5f);
        const float z = s.pos("lorry").z;
        s.car("lorry").brake = 1.0f;
        s.step(2);
        CHECK(s.car("trailer").brake == 1.0f);
        CHECK(s.car("second").brake == 1.0f);
        CHECK(s.car("second").throttle == 0.0f);
        float worst = 0.0f;
        for (int i = 0; i < 600 && s.car("lorry").speed > 0.2f; ++i) {
            s.step();
            worst = std::max(worst, s.angle("second", "lorry"));
        }
        CHECK(worst < 5.0f);
        CHECK(s.car("lorry").speed <= 0.2f);
        // Held on the brake it does not take that for a wish to back up.
        const Json info = s.call("vehicle.info", {{"entity", "trailer"}});
        CHECK(info["coupledTo"] == "lorry");
        CHECK(info["follows"] == "lorry");
        CHECK(info["trailers"] == Json::array({"second"}));
        CHECK(info["gear"] == 0);
        return z - s.pos("lorry").z;
    };
    const float with = stop(7000.0f), without = stop(0.0f);
    std::printf("[trailer] braking from 15 m/s: %.2f m with the trailers' brakes, %.2f m without\n", with, without);
    CHECK(with < 0.7f * without);
}

TEST_CASE("vehicle trailer: braking only the tractor on ice folds the rig (jackknife)") {
    const auto folds = [](float brake) {
        const Car lorry = lorry_spec();
        Trailer t = semi("trailer", "lorry", behind(lorry));
        t.brake = 0.0f;
        t.yaw = 3.0f;
        Sim s({ground_node(0.0f, "ice"), car_node(lorry), trailer_node(t)});
        s.seconds(1.0f);
        s.roll({"lorry", "trailer"}, 15.0f);
        s.seconds(0.2f);
        s.car("lorry").brake = brake;
        float worst = 0.0f;
        for (int i = 0; i < 600; ++i) {
            s.step();
            worst = std::max(worst, s.angle("trailer", "lorry"));
        }
        return worst;
    };
    const float braking = folds(1.0f), coasting = folds(0.0f);
    std::printf("[trailer] articulation on ice: %.1f deg braking the tractor, %.1f deg coasting\n", braking, coasting);
    CHECK(braking > 45.0f);
    CHECK(coasting < 10.0f);
}

TEST_CASE(
    "vehicle trailer: a trailer ten times the car's mass on two and three axles stands, holds, brakes and reverses") {
    for (const bool three : {false, true}) {
        CAPTURE(three);
        Car car;
        car.hitchHeight = 0.55f;
        car.vehicle = Json::object({{"autoReverse", false}});
        Trailer t;
        t.tractor = "car";
        t.hitch = behind(car);
        t.mass = 11500.0f;
        t.length = 6.0f;
        t.axles = three ? std::vector<float>{-0.9f, 0.4f, 1.7f} : std::vector<float>{-0.3f, 1.1f};
        t.radius = 0.45f;
        t.brake = three ? 3000.0f : 4500.0f;
        t.twin = three;
        {
            Sim s({ground_node(), car_node(car), trailer_node(t)});
            s.seconds(3.0f);
            const Vec3 at = s.pos("trailer"), mine = s.pos();
            s.seconds(5.0f);
            CHECK(length(s.pos("trailer") - at) < 0.002f);
            CHECK(length(s.pos() - mine) < 0.002f);
            CHECK(s.gap() < 0.03f);
            CHECK(s.up().y > 0.99f);
            CHECK(s.up("trailer").y > 0.999f);
            // Braking from walking-town speed.
            s.roll({"car", "trailer"}, 10.0f);
            s.seconds(0.2f);
            s.car().brake = 1.0f;
            float worst = 0.0f;
            for (int i = 0; i < 900; ++i) {
                s.step();
                worst = std::max(worst, s.angle("trailer", "car"));
            }
            CHECK(worst < 8.0f);
            CHECK(std::fabs(s.car().speed) < 0.3f);
            CHECK(s.gap() < 0.08f);
            CHECK(s.up().y > 0.98f);
        }
        {
            // Held by the handbrake on a slope of 8 degrees.
            car.vehicle = Json::object({{"handbrake", 1.0}, {"gear", 0}, {"autoReverse", false}});
            t.brake = 6000.0f;
            const float a = 8.0f * kPi / 180.0f;
            car.rotation = {8, 0, 0};
            Trailer on = t;
            Car placed = car;
            Json lorryNode = car_node(placed);
            // Both lie on the slope: the trailer is placed along it.
            Json trailerNode = trailer_node(on);
            Json& tt = trailerNode["components"]["Transform"];
            const double z = tt["position"][2].get<double>();
            tt["position"] = vec(0, -z * std::sin(a), z * std::cos(a));
            tt["rotation"] = vec(8, 0, 0);
            Sim s({ground_node(8.0f), lorryNode, trailerNode});
            s.seconds(4.0f);
            const Vec3 at = s.pos("trailer");
            s.seconds(5.0f);
            CHECK(s.car("trailer").handbrake == 1.0f);
            CHECK(length(s.pos("trailer") - at) < 0.05f);
            CHECK(s.gap() < 0.1f);
        }
    }
}

TEST_CASE("vehicle trailer: it backs up with the car, and a steered rear axle turns under load") {
    Car car;
    car.hitchHeight = 0.55f;
    Trailer t;
    t.tractor = "car";
    t.hitch = behind(car);
    t.mass = 600.0f;
    t.length = 3.0f;
    t.radius = 0.3f;
    {
        Sim s({ground_node(), car_node(car), trailer_node(t)});
        s.seconds(1.0f);
        s.car().throttle = 0.25f;
        s.car().gear = -1;
        s.seconds(3.0f);
        CHECK(s.car().speed < -1.0f);
        CHECK(s.pos("trailer").z > s.pos().z);
        CHECK(s.angle("trailer", "car") < 10.0f);
        CHECK(s.gap() < 0.05f);
        CHECK(s.car("trailer").gear == 0);
    }
    {
        Car lorry = lorry_spec();
        lorry.rearWheel = Json::object({{"steered", "yes"}});
        Sim s({ground_node(), car_node(lorry), trailer_node(semi("trailer", "lorry", behind(lorry)))});
        s.seconds(1.0f);
        s.car("lorry").steer = 0.5f;
        s.car("lorry").throttle = 0.5f;
        s.seconds(8.0f);
        CHECK(s.car("lorry").speed > 2.0f);
        CHECK(s.wheel("lorry", 0).steeringAngle > 3.0f);
        CHECK(s.wheel("lorry", 4).steeringAngle < -1.0f);
        CHECK(s.up("lorry").y > 0.97f);
        CHECK(s.up("trailer").y > 0.97f);
        CHECK(s.gap() < 0.1f);
    }
}

TEST_CASE("vehicle trailer: hitching in play moves nothing with a jolt, unhitching leaves it braked") {
    Car car;
    car.hitchHeight = 0.55f;
    car.vehicle = Json::object({{"autoReverse", false}});
    Trailer t;
    t.axles = {-0.7f, 0.9f};  // a loose trailer must stand by itself
    t.hitch = behind(car);
    t.hitch.z += 0.5f;
    t.mass = 700.0f;
    t.length = 3.0f;
    t.radius = 0.3f;
    Sim s({ground_node(), car_node(car), trailer_node(t)});
    s.seconds(3.0f);
    CHECK_FALSE(s.world().get<Joint3D>(s.find("trailer")));
    CHECK(s.fail("vehicle.hitch", {{"entity", "car"}, {"range", 0.2}}).find("nearest free hitch") != std::string::npos);
    CHECK(s.fail("vehicle.unhitch", {{"entity", "car"}}).find("nothing is coupled") != std::string::npos);
    CHECK_FALSE(s.world().get<Joint3D>(s.find("trailer")));

    const Vec3 mine = s.pos(), theirs = s.pos("trailer");
    const Json done = s.call("vehicle.hitch", {{"entity", "car"}});
    CHECK(done["trailer"] == "trailer");
    CHECK(done["tractor"] == "car");
    CHECK(done["hitch"] == "car_hitch");
    CHECK(done["distance"].get<double>() == doctest::Approx(0.5).epsilon(0.1));
    float fastest = 0.0f;
    for (int i = 0; i < 300; ++i) {
        s.step();
        fastest = std::max({fastest, length(s.body().velocity), length(s.body("trailer").velocity)});
    }
    CHECK(fastest < 0.6f);
    CHECK(s.car("trailer").couplingGap == 0.0f);
    CHECK(s.gap() < 0.02f);
    CHECK(length(s.to_world("trailer", s.joint().anchor) - s.world().world_matrix(s.find("car_hitch")).translation()) <
          0.05f);
    CHECK(length((s.pos() - s.pos("trailer")) - (mine - theirs)) == doctest::Approx(0.5f).epsilon(0.1));
    CHECK(s.fail("vehicle.hitch", {{"entity", "trailer"}}).find("already coupled") != std::string::npos);

    s.car().throttle = 0.6f;
    s.seconds(4.0f);
    CHECK(s.car().speed > 4.0f);
    CHECK(s.gap() < 0.05f);
    s.car().throttle = 0.0f;
    s.car().brake = 1.0f;
    s.seconds(6.0f);
    const Json loose = s.call("vehicle.unhitch", {{"entity", "car"}});
    CHECK(loose["trailers"] == Json::array({"trailer"}));
    CHECK(s.joint().broken);
    CHECK(s.car("trailer").handbrake == 1.0f);
    const Vec3 left = s.pos("trailer");
    s.car().brake = 0.0f;
    s.car().gear = 1;
    s.car().throttle = 0.6f;
    s.seconds(3.0f);
    CHECK(length(s.pos("trailer") - left) < 0.1f);
    CHECK(length(s.pos() - s.pos("trailer")) > 8.0f);
    // And back: within range again, the same joint couples.
    s.car().throttle = 0.0f;
    Vec3 beside = left;
    beside.z -= length(mine - theirs) - 0.3f;
    s.call("vehicle.set", {{"entity", "car"}, {"position", vec(beside.x, 0, beside.z)}, {"yaw", 0}});
    s.seconds(1.0f);
    s.call("vehicle.hitch", {{"entity", "trailer"}});
    s.seconds(3.0f);
    CHECK_FALSE(s.joint().broken);
    CHECK(s.gap() < 0.02f);
}

TEST_CASE("vehicle trailer: a second trailer goes to the free hitch, and vehicle.info talks about a trailer as one") {
    Car car;
    car.hitchHeight = 0.55f;
    Json tractor = car_node(car);
    Vec3 left = behind(car), right = left;
    left.x -= 1.4f;
    right.x += 1.4f;
    tractor["children"].push_back(point("left", "hitch", left.x, left.y, left.z));
    tractor["children"].push_back(point("right", "hitch", right.x, right.y, right.z));
    std::vector<Json> scene{ground_node()};
    // The middle hitch away: only the two sides.
    Json kept = Json::array();
    for (const Json& child : tractor["children"])
        if (child["id"] != "car_hitch") kept.push_back(child);
    tractor["children"] = kept;
    scene.push_back(tractor);
    for (const char* id : {"a", "b"}) {
        Trailer t;
        t.id = id;
        t.axles = {-0.7f, 0.9f};
        t.hitch = std::string(id) == "a" ? left : right;
        t.hitch.z += 0.3f;
        // The second one stands nearer to the hitch of the first than to its own.
        if (std::string(id) == "b") t.hitch.x = -0.05f;
        t.mass = 300.0f;
        t.length = 2.0f;
        t.track = 0.8f;
        t.radius = 0.3f;
        t.body = Json::object();
        Json n = trailer_node(t);
        n["components"]["Collider3D"]["size"] = vec(0.4, 1.0, 2.0);
        scene.push_back(n);
    }
    Sim s(scene);
    s.seconds(1.0f);
    const Json info = s.call("vehicle.info", {{"entity", "a"}});
    const std::string why = info["why"].dump();
    CHECK(why.find("has no engine") != std::string::npos);
    CHECK(why.find("throttle") == std::string::npos);
    CHECK(why.find("neutral") == std::string::npos);
    CHECK(s.call("vehicle.hitch", {{"entity", "a"}, {"range", 3}})["hitch"] == "left");
    s.seconds(2.0f);
    CHECK(s.call("vehicle.hitch", {{"entity", "b"}, {"range", 3}})["hitch"] == "right");
    s.seconds(8.0f);
    CHECK(s.car("b").couplingGap == 0.0f);
    CHECK(length(s.pos("right") - s.to_world("b", s.joint("b").anchor)) < 0.05f);

    s.call("vehicle.unhitch", {{"entity", "b"}});
    s.world().set_active(s.find("b"), false);
    CHECK(s.fail("vehicle.hitch", {{"entity", "b"}}).find("is disabled") != std::string::npos);
}

TEST_CASE("vehicle trailer: a coupling turned past its limits is refused, and a script hitches and hears it") {
    Car car;
    car.hitchHeight = 0.55f;
    car.script = "drive.js";
    Trailer t;
    t.axles = {-0.7f, 0.9f};
    t.hitch = behind(car);
    t.hitch.z += 0.3f;
    t.mass = 500.0f;
    t.length = 3.0f;
    t.radius = 0.3f;
    {
        Trailer turned = t;
        turned.yaw = 120.0f;
        turned.drawbar = 2.5f;  // clear of the car
        Car plain = car;
        plain.script.clear();
        Sim s({ground_node(), car_node(plain), trailer_node(turned)});
        s.seconds(1.0f);
        CHECK(s.fail("vehicle.hitch", {{"entity", "car"}}).find("past a limit") != std::string::npos);
        CHECK_FALSE(s.world().get<Joint3D>(s.find("trailer")));
    }
    Sim s({ground_node(), car_node(car), trailer_node(t)}, {}, R"(
        import { Behaviour } from "factoria";
        export default class Drive extends Behaviour {
          onFixedUpdate() {
            this.frame = (this.frame ?? 0) + 1;
            const v = this.entity.vehicle;
            if (this.frame === 60) v.hitch({ other: "trailer", range: 2 });
            if (this.frame === 120) v.unhitch();
          }
        })");
    s.step(90);
    REQUIRE(s.world().get<Joint3D>(s.find("trailer")));
    CHECK_FALSE(s.joint().broken);
    CHECK(s.call("vehicle.info", {{"entity", "car"}})["trailers"] == Json::array({"trailer"}));
    s.step(60);
    CHECK(s.joint().broken);
}

TEST_CASE("vehicle trailer: breakForce lets a coupling go") {
    Car car;
    car.hitchHeight = 0.55f;
    Trailer t;
    t.tractor = "car";
    t.hitch = behind(car);
    t.mass = 3000.0f;
    t.length = 3.0f;
    t.radius = 0.3f;
    t.joint = Json::object({{"breakForce", 6000}});
    Sim s({ground_node(), car_node(car), trailer_node(t)});
    s.seconds(2.0f);
    CHECK_FALSE(s.joint().broken);
    s.roll({"car"}, 10.0f);  // the car leaves at once, the trailer does not: the coupling takes the whole tug
    s.car().throttle = 1.0f;
    s.seconds(3.0f);
    CHECK(s.joint().broken);
    CHECK(length(s.pos() - s.pos("trailer")) > 8.0f);
    CHECK_FALSE(s.call("vehicle.info", {{"entity", "car"}}).contains("trailers"));
}

TEST_CASE("vehicle trailer: a rig saved coupled at speed goes on, and the hash does not depend on the threads") {
    const Car lorry = lorry_spec();
    Car loose;
    loose.hitchHeight = 0.55f;
    loose.position = {12, 0, 0};
    Trailer spare;
    spare.id = "spare";
    spare.axles = {-0.7f, 0.9f};
    spare.hitch = behind(loose);
    spare.hitch.z += 0.4f;
    spare.mass = 600.0f;
    spare.length = 3.0f;
    spare.radius = 0.3f;
    Car bike;
    bike.id = "bike";
    bike.preset = "motorbike";
    bike.position = {-8, 0, 0};
    const std::vector<Json> scene{
        ground_node(),   car_node(lorry),     trailer_node(semi("trailer", "lorry", behind(lorry))),
        car_node(loose), trailer_node(spare), car_node(bike)};
    const auto drive = [](Sim& s) {
        s.car("lorry").throttle = 0.8f;
        s.car("lorry").steer = 0.2f;
        s.car("bike").throttle = 0.4f;
        s.car("bike").steer = -0.2f;
    };
    const auto run = [&](const std::string& threads) {
        Sim s(scene, threads);
        s.seconds(1.0f);
        s.call("vehicle.hitch", {{"entity", "car"}});
        drive(s);
        std::vector<std::string> hashes;
        for (int i = 0; i < 18; ++i) {
            s.step(10);
            hashes.push_back(s.hash());
        }
        return hashes;
    };
    const std::vector<std::string> base = run("0");
    CHECK(base.front() != base.back());
    CHECK(run("1") == base);
    CHECK(run("8") == base);

    Sim s(scene);
    s.seconds(1.0f);
    drive(s);
    s.seconds(5.0f);
    s.call("vehicle.hitch", {{"entity", "car"}});
    s.step(30);  // the second trailer is still sliding onto its hitch
    CHECK(s.car("spare").couplingGap > 0.0f);
    const Json saved = save_scene(s.world());
    Sim other({ground_node()});
    REQUIRE(other.e.load_scene_json_now(saved, "saved").empty());
    CHECK(other.car("spare").couplingGap == doctest::Approx(s.car("spare").couplingGap).epsilon(0.001));
    s.seconds(2.0f);
    other.seconds(2.0f);
    for (const char* id : {"lorry", "trailer", "car", "spare", "bike"}) {
        CAPTURE(id);
        CHECK(length(other.pos(id) - s.pos(id)) < 0.5f);
    }
    CHECK(other.gap() < 0.05f);
    CHECK(other.gap("spare") < 0.02f);
    CHECK(other.car("bike").leanTarget == doctest::Approx(s.car("bike").leanTarget).epsilon(0.05));
}

namespace {

Car bike_spec() {
    Car c;
    c.preset = "motorbike";
    return c;
}

// Holds `speed` for `frames` steps.
void cruise(Sim& s, float speed, int frames) {
    for (int i = 0; i < frames; ++i) {
        const float error = speed - s.car().speed;
        s.car().throttle = std::clamp(0.3f * error, 0.0f, 1.0f);
        s.car().brake = std::clamp(-0.3f * error - 0.3f, 0.0f, 1.0f);
        s.step();
    }
}

}  // namespace

TEST_CASE("vehicle bike: it stands a minute parked and rolling at 5 and 40 m/s") {
    for (const float speed : {0.0f, 5.0f, 40.0f}) {
        CAPTURE(speed);
        Sim s({ground_node(), car_node(bike_spec())});
        s.seconds(1.0f);
        if (speed > 0.0f) {
            s.roll({"car"}, speed);
        }
        float worst = 0.0f;
        for (int i = 0; i < 60; ++i) {
            if (speed > 0.0f)
                cruise(s, speed, 60);
            else
                s.step(60);
            worst = std::max(worst, std::fabs(s.lean()));
        }
        std::printf("[bike] 60 s at %.0f m/s: worst lean %.3f deg, speed %.2f\n", speed, worst, s.car().speed);
        CHECK(worst < 2.0f);
        if (speed > 0.0f) CHECK(s.car().speed == doctest::Approx(speed).epsilon(0.1));
        const Json info = s.call("vehicle.info", {{"entity", "car"}});
        CHECK_FALSE(info["fallen"].get<bool>());
    }
}

TEST_CASE("vehicle bike: in a steady turn it leans atan(v^2 / (R g)) to the inside") {
    for (const auto& [speed, steer] : {std::pair{8.0f, 0.3f}, std::pair{20.0f, 0.35f}, std::pair{12.0f, -1.0f}}) {
        CAPTURE(speed);
        CAPTURE(steer);
        Sim s({ground_node(), car_node(bike_spec())});
        s.seconds(1.0f);
        s.roll({"car"}, speed);
        cruise(s, speed, 30);
        s.car().steer = steer;
        cruise(s, speed, 420);
        double lean = 0.0, expected = 0.0;
        for (int i = 0; i < 120; ++i) {
            cruise(s, speed, 1);
            const Vec3 v = s.body().velocity;
            const float pace = std::sqrt(v.x * v.x + v.z * v.z);
            const float yaw = s.body().angularVelocity.y * kPi / 180.0f;
            const float radius = pace / std::fabs(yaw);
            lean += s.lean();
            expected += std::atan(pace * pace / (radius * kGravity)) * 180.0f / kPi * (steer > 0 ? 1.0f : -1.0f);
        }
        lean /= 120.0;
        expected /= 120.0;
        std::printf("[bike] %.0f m/s steer %.2f: lean %.2f deg, atan(v^2/Rg) %.2f deg\n", speed, steer, lean, expected);
        CHECK(std::fabs(expected) > 5.0);
        CHECK(std::fabs(expected) < 47.0);
        CHECK(lean == doctest::Approx(expected).epsilon(0.05));
    }
}

TEST_CASE("vehicle bike: the model of the front wheel turns as far as the wheel does, not as the handlebar asked") {
    Json bike = car_node(bike_spec());
    bike["children"][0]["components"]["Wheel"]["visual"] = "tyre";
    bike["children"].push_back(node("tyre", Json::object({{"Transform", place(0, 0.3, 0)}})));
    Sim s({ground_node(), bike});
    s.seconds(1.0f);
    s.roll({"car"}, 15.0f);
    cruise(s, 15.0f, 30);
    s.car().steer = 1.0f;
    cruise(s, 15.0f, 240);
    const float angle = s.wheel("car", 0).steeringAngle;
    CHECK(angle > 0.5f);
    CHECK(angle < s.car().steeringAngle - 1.0f);  // cut down at speed
    // The axle of the model, seen from above.
    const Vec3 axle = Quat::from_euler_deg(s.world().get<Transform>(s.find("tyre"))->rotation).rotate({1, 0, 0});
    CHECK(std::atan2(axle.z, axle.x) * 180.0f / kPi == doctest::Approx(angle).epsilon(0.02));
}

TEST_CASE("vehicle bike: a low fallAngle keeps the turns gentle instead of throwing it over") {
    Car spec = bike_spec();
    spec.vehicle = Json::object({{"fallAngle", 35}});
    Sim s({ground_node(), car_node(spec)});
    s.seconds(1.0f);
    s.roll({"car"}, 12.0f);
    cruise(s, 12.0f, 30);
    s.car().steer = 1.0f;
    float most = 0.0f;
    for (int i = 0; i < 480; ++i) {
        cruise(s, 12.0f, 1);
        most = std::max(most, std::fabs(s.lean()));
    }
    CHECK(most > 15.0f);
    CHECK(most < 32.0f);
}

TEST_CASE("vehicle bike: past its fall angle or without a foot it falls, and gets up again") {
    {
        Car bike = bike_spec();
        bike.rotation = {0, 0, -75};  // leaning right, past the 65 degrees
        bike.position = {0, 0.5f, 0};
        Sim s({ground_node(), car_node(bike)});
        s.seconds(4.0f);
        CHECK(std::fabs(s.lean()) > 65.0f);
        CHECK(s.call("vehicle.info", {{"entity", "car"}})["fallen"].get<bool>());
        s.call("vehicle.set", {{"entity", "car"}, {"upright", true}});
        s.seconds(2.0f);
        CHECK(std::fabs(s.lean()) < 2.0f);
    }
    // A knock: a light box against it is caught, a heavy one throws it over and nothing picks it up by itself.
    for (const auto& [weight, falls] : {std::pair{5.0f, false}, std::pair{600.0f, true}}) {
        CAPTURE(weight);
        const Json box =
            node("box", Json::object({{"Transform", place(-1.2, 1.0, 0)},
                                      {"RigidBody3D", Json::object({{"mass", weight}})},
                                      {"Collider3D", Json::object({{"shape", "box"}, {"size", vec(0.4, 0.4, 0.4)}})}}));
        Sim s({ground_node(), car_node(bike_spec()), box});
        s.body("box").velocity = {falls ? 12.0f : 3.0f, 1.0f, 0};  // m/s, at the bike's left side
        s.seconds(5.0f);
        std::printf("[bike] hit by %.0f kg: lean %.1f deg\n", weight, s.lean());
        if (falls)
            CHECK(std::fabs(s.lean()) > 65.0f);
        else
            CHECK(std::fabs(s.lean()) < 2.0f);
    }
    for (const char* stand : {"auto", "rider", "none"}) {
        CAPTURE(stand);
        Car bike = bike_spec();
        bike.vehicle = Json::object({{"stand", stand}});
        Sim s({ground_node(), car_node(bike)});
        s.seconds(8.0f);
        if (std::string(stand) == "none")
            CHECK(std::fabs(s.lean()) > 40.0f);
        else
            CHECK(std::fabs(s.lean()) < 2.0f);
    }
    // Tilted 35 degrees standing still: a foot holds 20 degrees, not more.
    for (const char* stand : {"auto", "rider"}) {
        CAPTURE(std::string(stand));
        Car bike = bike_spec();
        bike.vehicle = Json::object({{"stand", stand}});
        bike.rotation = {0, 0, -35};
        bike.position = {0, 0.05f, 0};
        Sim s({ground_node(), car_node(bike)});
        s.seconds(5.0f);
        if (std::string(stand) == "rider")
            CHECK(std::fabs(s.lean()) > 40.0f);
        else
            CHECK(std::fabs(s.lean()) < 2.0f);
    }
    {
        // Rolling, a bike with no stand balances like any other.
        Car bike = bike_spec();
        bike.vehicle = Json::object({{"stand", "none"}});
        Sim s({ground_node(), car_node(bike)});
        s.step(1);
        s.roll({"car"}, 10.0f);
        cruise(s, 10.0f, 600);
        CHECK(std::fabs(s.lean()) < 2.0f);
    }
}

TEST_CASE("vehicle bike: pitchAssist keeps the wheels down, without it the throttle lifts the front") {
    const auto pull = [](float assist, bool brake) {
        Car bike = bike_spec();
        bike.vehicle =
            Json::object({{"pitchAssist", assist},
                          {"torqueCurve", Json::array({Json::array({1000, 200}), Json::array({12000, 200})})}});
        bike.wheel = Json::object({{"brakeTorque", brake ? 1500 : 300}, {"tyreGrip", 1.6}});
        Sim s({ground_node(), car_node(bike)});
        s.seconds(1.0f);
        if (brake) {
            s.roll({"car"}, 20.0f);
            s.step(5);
            s.car().brake = 1.0f;
        } else {
            s.car().throttle = 1.0f;
        }
        float worst = 0.0f;
        for (int i = 0; i < 150; ++i) {
            s.step();
            const float pitch = std::asin(std::clamp(s.axis("car", {0, 0, -1}).y, -1.0f, 1.0f)) * 180.0f / kPi;
            worst = std::max(worst, brake ? -pitch : pitch);
        }
        return worst;
    };
    const float held = pull(1.0f, false), free = pull(0.0f, false);
    const float heldNose = pull(1.0f, true), freeNose = pull(0.0f, true);
    std::printf("[bike] wheelie %.1f deg held, %.1f free; stoppie %.1f held, %.1f free\n", held, free, heldNose,
                freeNose);
    CHECK(held < 8.0f);
    CHECK(free > held + 10.0f);
    CHECK(heldNose < 8.0f);
    CHECK(freeNose > heldNose + 5.0f);
}
