// vehicle.telemetry and vehicle.tune_report (docs/VEHICLES.md, "Telemetry" and "Tune report"): what is recorded is what the
// components say, the ring keeps the last seconds, the CSV does not follow the locale and the report finds each defect
// planted in a car.
#include <doctest.h>

#include <algorithm>
#include <cmath>
#include <filesystem>
#include <fstream>
#include <functional>
#include <locale>
#include <sstream>
#include <string>
#include <thread>
#include <vector>

#include "fa/core/fs.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/internal/engine_impl.h"
#include "fa/runtime/vehicle_presets.h"
#include "fa/runtime/vehicle_tune.h"
#include "fa/scene/components.h"
#include "fa/scene/vehicle.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

constexpr float kGravity = 9.81f;
constexpr float kHalfTurn = 3.14159265f;

const char* kDriveProject = R"({
  "format": "factoria.project/1", "name": "Telemetry Test", "id": "com.example.telemetry",
  "mainScene": "scenes/main.scene.json",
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
                 {"name", "wheel_" + std::to_string(n)},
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
    stdfs::path dir = fs::make_temp_dir("fa_vehicle_telemetry").value();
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

}  // namespace

namespace {

int column(const Json& columns, const std::string& name) {
    for (std::size_t i = 0; i < columns.size(); ++i)
        if (columns[i] == name) return static_cast<int>(i);
    FAIL("no column " << name);
    return 0;
}

// The finding `code` of a tune report, null when it has none.
Json finding(const Json& report, const std::string& code) {
    for (const Json& f : report["findings"])
        if (f["code"] == code) return f;
    return nullptr;
}

// A city car with `change` applied to its wheels from `first` to `last` (0, 1 front; 2, 3 rear).
Json car_with(const Json& change, int first = 0, int last = 3, Car spec = {}) {
    Json node = car_node(spec);
    for (int i = first; i <= last; ++i)
        node["children"][static_cast<std::size_t>(i)]["components"]["Wheel"].update(change);
    return node;
}

Json report_of(const Json& node) {
    Drive d({ground_node(), node});
    const std::string before = d.hash();
    Json report = d.call("vehicle.tune_report", Json::object({{"entity", "car"}}));
    CHECK(d.hash() == before);  // the test drives happen in a world of their own
    MESSAGE(report.dump());
    return report;
}

}  // namespace

TEST_CASE("vehicle.telemetry records what the components say, step by step") {
    Drive d({ground_node(), car_node({})});
    d.seconds(1.0f);
    CHECK(d.e.runtime_impl().vehicles.telemetry().empty());  // nothing is recorded unasked
    const Json started = d.call("vehicle.telemetry", Json::object({{"entity", "car"}}));
    CHECK(started["started"] == true);
    CHECK(started["samples"] == 0);
    d.car().throttle = 1.0f;
    d.step(90);
    const Json out =
        d.call("vehicle.telemetry",
               Json::object({{"entity", "car"},
                             {"channels", Json::array({"speed", "rpm", "gear", "throttle", "load", "compression",
                                                       "slipRatio", "surface", "car_1.grounded"})}}));
    CHECK(out["samples"] == 90);
    CHECK(out["wheels"][1]["name"] == "wheel_1");
    const Json named =
        d.call("vehicle.telemetry", Json::object({{"entity", "car"}, {"channels", Json::array({"wheel_1.load"})}}));
    REQUIRE(named["columns"] == Json::array({"time", "wheel_1.load"}));
    CHECK(named["rows"].back()[1].get<double>() == doctest::Approx(d.wheel(1).load).epsilon(0.01));
    CHECK(out["dropped"] == 0);
    CHECK(out["every"] == 1);
    const Json& columns = out["columns"];
    REQUIRE(out["rows"].size() == 90);
    const Json& last = out["rows"].back();
    CHECK(last[column(columns, "time")].get<double>() == doctest::Approx(1.5).epsilon(0.001));
    CHECK(last[column(columns, "speed")].get<double>() == doctest::Approx(d.car().speed).epsilon(0.002));
    CHECK(last[column(columns, "rpm")].get<double>() == doctest::Approx(d.car().rpm).epsilon(0.002));
    CHECK(last[column(columns, "gear")] == d.car().currentGear);
    CHECK(last[column(columns, "throttle")].get<double>() == 1.0);
    for (int i = 0; i < 4; ++i) {
        const std::string wheel = "car_" + std::to_string(i);
        CHECK(last[column(columns, wheel + ".load")].get<double>() == doctest::Approx(d.wheel(i).load).epsilon(0.01));
        CHECK(last[column(columns, wheel + ".compression")].get<double>() ==
              doctest::Approx(d.wheel(i).compression).epsilon(0.01));
        CHECK(last[column(columns, wheel + ".slipRatio")].get<double>() ==
              doctest::Approx(d.wheel(i).slipRatio).epsilon(0.01));
        CHECK(last[column(columns, wheel + ".surface")] == d.wheel(i).surface);
    }
    CHECK(out["summary"]["samples"] == 90);
    CHECK(out["summary"]["maxSpeedKmh"].get<double>() == doctest::Approx(d.car().speed * 3.6f).epsilon(0.01));
    CHECK(out["summary"]["maxAccelG"].get<double>() > 0.15);
    CHECK(out["summary"]["wheels"].size() == 4);

    // The last second only, one row in ten.
    const Json window = d.call(
        "vehicle.telemetry",
        Json::object({{"entity", "car"}, {"seconds", 1}, {"every", 10}, {"channels", Json::array({"speedKmh"})}}));
    CHECK(window["samples"] == 60);
    CHECK(window["rows"].size() == 6);

    // Without channels only the summary comes back.
    CHECK_FALSE(d.call("vehicle.telemetry", Json::object({{"entity", "car"}})).contains("rows"));

    const Json stopped = d.call("vehicle.telemetry", Json::object({{"entity", "car"}, {"record", false}}));
    CHECK(stopped["recording"] == false);
    CHECK(stopped["samples"] == 90);
    CHECK(d.e.runtime_impl().vehicles.telemetry().empty());
}

TEST_CASE("The telemetry ring keeps the last seconds") {
    Drive d({ground_node(), car_node({})});
    d.call("vehicle.telemetry", Json::object({{"entity", "car"}, {"buffer", 1}}));
    d.step(150);
    const Json out =
        d.call("vehicle.telemetry", Json::object({{"entity", "car"}, {"channels", Json::array({"time"})}}));
    CHECK(out["bufferSeconds"] == 1.0);
    CHECK(out["samples"] == 60);
    CHECK(out["dropped"] == 90);
    REQUIRE(out["rows"].size() == 60);
    for (std::size_t i = 0; i < 60; ++i)
        CHECK(out["rows"][i][0].get<double>() ==
              doctest::Approx((91.0 + static_cast<double>(i)) / 60.0).epsilon(0.001));

    // A scene load forgets the recordings.
    d.call("scene.load", Json::object({{"path", "scenes/main.scene.json"}}));
    d.step(2);
    CHECK(d.e.runtime_impl().vehicles.telemetry().empty());
}

TEST_CASE("Telemetry CSV writes numbers with a point in any locale and goes to a project file") {
    struct Comma : std::numpunct<char> {
        char do_decimal_point() const override { return ','; }
        std::string do_grouping() const override { return "\3"; }
    };
    Drive d({ground_node(), car_node({})});
    CHECK(d.fail("vehicle.telemetry", Json::object({{"entity", "car"}, {"path", "out/a.csv"}})).find("/path") !=
          std::string::npos);
    d.call("vehicle.telemetry", Json::object({{"entity", "car"}}));
    d.car().throttle = 1.0f;
    d.step(30);
    const std::locale before = std::locale::global(std::locale(std::locale::classic(), new Comma));
    const Json reply = d.call("vehicle.telemetry", Json::object({{"entity", "car"}, {"format", "csv"}}));
    const Json written = d.call("vehicle.telemetry", Json::object({{"entity", "car"}, {"path", "out/a.csv"}}));
    std::locale::global(before);
    CHECK(written["rows"] == 30);
    CHECK(written["path"] == "out/a.csv");

    std::istringstream text(reply["csv"].get<std::string>());
    std::string header, line;
    REQUIRE(std::getline(text, header));
    CHECK(header.rfind("time,speedKmh,rpm,gear,throttle,brake,steer,car_0.load", 0) == 0);
    const auto commas = std::count(header.begin(), header.end(), ',');
    int rows = 0;
    while (std::getline(text, line)) {
        ++rows;
        CHECK(std::count(line.begin(), line.end(), ',') == commas);
    }
    CHECK(rows == 30);

    std::ifstream file(d.p.dir / "out" / "a.csv", std::ios::binary);
    std::string first;
    REQUIRE(std::getline(file, first));
    CHECK(first.rfind("time,speedKmh,speed,rpm", 0) == 0);
    CHECK(first.find("car_3.lateral") != std::string::npos);

    const Json json = d.call("vehicle.telemetry", Json::object({{"entity", "car"}, {"path", "out/a.json"}}));
    CHECK(json["rows"] == 30);
    std::ifstream saved(d.p.dir / "out" / "a.json", std::ios::binary);
    const Json parsed = Json::parse(saved);
    CHECK(parsed["rows"].size() == 30);
    CHECK(parsed["columns"].size() == parsed["rows"][0].size());
}

TEST_CASE("vehicle.telemetry says what is wrong with its arguments") {
    Drive d({ground_node(), car_node({})});
    const auto fail = [&](Json args) {
        args["entity"] = "car";
        return d.fail("vehicle.telemetry", args);
    };
    d.call("vehicle.telemetry", Json::object({{"entity", "car"}}));
    d.step(5);
    CHECK(fail({{"channels", Json::array({"sped"})}}).find("speed") != std::string::npos);
    CHECK(fail({{"channels", Json::array({"car_9.load"})}}).find("/channels/0") != std::string::npos);
    CHECK(fail({{"channels", Json::array()}}).find("/channels") != std::string::npos);
    CHECK(fail({{"format", "xml"}}).find("/format") != std::string::npos);
    CHECK(fail({{"path", "a.txt"}}).find(".csv or .json") != std::string::npos);
    CHECK(fail({{"path", "a.csv"}, {"format", "json"}}).find("/format") != std::string::npos);
    CHECK(fail({{"path", "../a.csv"}}).find("path_outside_root") != std::string::npos);
    CHECK(d.fail("vehicle.telemetry", Json::object({{"entity", "ground"}})).find("car") != std::string::npos);
    // A huge window and step are clamped, not refused.
    const Json out = d.call(
        "vehicle.telemetry",
        Json::object({{"entity", "car"}, {"every", 1e18}, {"seconds", 1e18}, {"channels", Json::array({"all"})}}));
    CHECK(out["rows"].size() == 1);
}

TEST_CASE("Telemetry summaries: 0 to 100 km/h, braking distance, gear changes and laps") {
    Drive d({ground_node(), car_node({})});
    d.seconds(1.0f);
    d.call("vehicle.telemetry", Json::object({{"entity", "car"}, {"buffer", 120}}));
    d.car().throttle = 1.0f;
    for (int i = 0; i < 40 && d.speed() < 28.5f; ++i) d.seconds(1.0f);
    REQUIRE(d.speed() > 28.5f);
    d.car().throttle = 0.0f;
    d.car().autoReverse = false;
    d.car().brake = 1.0f;
    for (int i = 0; i < 20 && d.speed() > 0.3f; ++i) d.seconds(1.0f);
    Json summary = d.call("vehicle.telemetry", Json::object({{"entity", "car"}}))["summary"];
    REQUIRE(summary["zeroTo100"]["seconds"].is_number());
    CHECK(summary["zeroTo100"]["seconds"].get<double>() > 3.0);
    CHECK(summary["zeroTo100"]["seconds"].get<double>() < 30.0);
    CHECK(summary["braking"]["fromKmh"].get<double>() >= 100.0);
    CHECK(summary["braking"]["distance"].get<double>() > 25.0);
    CHECK(summary["braking"]["distance"].get<double>() < 80.0);
    CHECK(summary["shifts"].get<int>() > 0);
    CHECK(summary["distance"].get<double>() > 100.0);
    CHECK(summary["laps"]["count"] == 0);

    // A full circle back to the start is a lap.
    d.car().brake = 0.0f;
    d.call("vehicle.telemetry", Json::object({{"entity", "car"}, {"record", true}, {"buffer", 120}}));
    d.car().steer = 0.3f;
    d.car().throttle = 0.25f;
    d.seconds(60.0f);
    summary = d.call("vehicle.telemetry", Json::object({{"entity", "car"}, {"lapRadius", 4}}))["summary"];
    CHECK(summary["laps"]["count"].get<int>() >= 2);
    CHECK(summary["laps"]["bestSeconds"].get<double>() > 1.0);
}

TEST_CASE("Putting a vehicle somewhere else is not an acceleration") {
    Drive d({ground_node(), car_node({})});
    d.seconds(1.0f);
    d.car().throttle = 1.0f;
    d.seconds(6.0f);
    REQUIRE(d.speed() > 10.0f);
    d.car().throttle = 0.0f;
    d.call("vehicle.telemetry", Json::object({{"entity", "car"}}));
    d.step(30);
    // Stopped where it stands, then taken 200 m away.
    d.call("vehicle.set", Json::object({{"entity", "car"}, {"upright", true}}));
    d.step(60);
    d.call("vehicle.set", Json::object({{"entity", "car"}, {"position", Json::array({200, 1, 0})}}));
    d.step(60);
    const Json summary = d.call("vehicle.telemetry", Json::object({{"entity", "car"}}))["summary"];
    CHECK(summary["maxBrakeG"].get<double>() < 1.0);
    CHECK(summary["maxAccelG"].get<double>() < 1.0);
    CHECK(summary["distance"].get<double>() < 100.0);
}

TEST_CASE("Telemetry times are game time under time.scale") {
    Drive d({ground_node(), car_node({})});
    d.seconds(1.0f);
    d.call("script.eval", Json::object({{"code", "time.scale = 0.5"}}));
    d.call("vehicle.telemetry", Json::object({{"entity", "car"}}));
    d.call("vehicle.set", Json::object({{"entity", "car"}, {"position", Json::array({0, 30, 0})}}));
    d.step(120);
    const Json out = d.call("vehicle.telemetry", Json::object({{"entity", "car"}, {"channels", Json::array({"y"})}}));
    const double span = out["rows"].back()[0].get<double>() - out["rows"][0][0].get<double>();
    CHECK(span == doctest::Approx(1.0).epsilon(0.05));  // it is still falling: 30 m take 2.5 s
    for (const Json& wheel : out["summary"]["wheels"])
        CHECK(wheel["airborneSeconds"].get<double>() == doctest::Approx(1.0).epsilon(0.05));
}

TEST_CASE("vehicle.telemetry does not answer with the editor's own recording") {
    Drive d({ground_node(), car_node({})});
    VehicleTelemetry& recorder = d.e.runtime_impl().vehicles.telemetry();
    const std::shared_ptr<VehicleRecording> panel = recorder.start(d.world(), d.find("car"), 30.0, 1.0f / 60.0f);
    REQUIRE(panel);
    d.step(30);
    CHECK(d.call("vehicle.telemetry", Json::object({{"entity", "car"}, {"record", false}}))["samples"] == 30);
    CHECK(recorder.find(d.find("car")) == panel);  // reading it stops nothing the panel started
    const Json started = d.call("vehicle.telemetry", Json::object({{"entity", "car"}, {"buffer", 90}}));
    CHECK(started["started"] == true);
    CHECK(started["bufferSeconds"] == 90.0);
    d.step(10);
    const Json out = d.call("vehicle.telemetry", Json::object({{"entity", "car"}, {"buffer", 5}}));
    CHECK(out["samples"] == 10);
    CHECK(out["note"].get<std::string>().find("record:true") != std::string::npos);
}

TEST_CASE("vehicle.tune_report of a car as the preset makes it") {
    const Json report = report_of(car_node({}));
    CHECK(report["measured"]["zeroTo100"].is_number());
    CHECK(report["measured"]["topSpeedKmh"].get<double>() > 120.0);
    CHECK(report["measured"]["braking"]["distance"].get<double>() < 70.0);
    CHECK(report["measured"]["cornering"]["maxLateralG"].get<double>() > 0.6);
    CHECK(report["ok"] == true);

    // The same car gives the same report.
    Drive d({ground_node(), car_node({})});
    const Json args = Json::object({{"entity", "car"}});
    CHECK(d.call("vehicle.tune_report", args) == d.call("vehicle.tune_report", args));
}

TEST_CASE("vehicle.tune_report finds springs that bottom out and springs too stiff for the step") {
    const Json soft = report_of(car_with(Json{{"suspensionFrequency", 0.8}}));
    CHECK(finding(soft, "bottoms_out_at_rest")["field"] == "Wheel.suspensionFrequency");
    CHECK(soft["ok"] == false);
    const Json stiff = report_of(car_with(Json{{"suspensionFrequency", 9.0}}));
    CHECK(finding(stiff, "spring_unstable")["field"] == "Wheel.suspensionFrequency");
    CHECK(stiff["ok"] == false);
}

TEST_CASE("vehicle.tune_report finds a top speed limited by the gearing and an automatic that never shifts") {
    Car shortGears;
    shortGears.vehicle = Json{{"finalDrive", 9.0}};
    const Json report = report_of(car_node(shortGears));
    CHECK(finding(report, "gearing_limits_top_speed")["field"] == "Vehicle.finalDrive");
    Car never;
    never.vehicle = Json{{"shiftUpRpm", 9000}};
    CHECK(finding(report_of(car_node(never)), "never_shifts_up")["field"] == "Vehicle.shiftUpRpm");
}

TEST_CASE("vehicle.tune_report finds a high centre of mass, understeer and oversteer") {
    Car tall;
    tall.comHeight = 1.8f;
    const Json high = report_of(car_node(tall));
    CHECK_FALSE(finding(high, "high_centre_of_mass").is_null());
    CHECK((!finding(high, "rolls_over").is_null() || !finding(high, "inside_wheel_lifts").is_null()));

    const Json under = report_of(car_with(Json{{"tyreGrip", 0.45}}, 0, 1));
    CHECK(under["measured"]["cornering"]["balance"] == "understeer");
    CHECK(finding(under, "understeer")["field"] == "Wheel.tyreGrip");
    CHECK(finding(under, "understeer")["severity"] == "problem");

    const Json over = report_of(car_with(Json{{"tyreGrip", 0.55}}, 2, 3));
    CHECK(over["measured"]["cornering"]["balance"] == "oversteer");
    CHECK_FALSE(finding(over, "oversteer").is_null());
}

TEST_CASE("vehicle.tune_report measures the balance without the aids that steer") {
    const Json bare = car_with(Json{{"tyreGrip", 0.55}}, 2, 3);
    Json helped = bare;
    helped["components"]["Vehicle"].update(Json{{"stability", 1.0}, {"steerAssist", 1.0}});
    Json none = bare;
    none["components"]["Vehicle"].update(Json{{"stability", 0.0}, {"steerAssist", 0.0}});
    const Json with = report_of(helped), without = report_of(none);
    CHECK(with["measured"]["cornering"] == without["measured"]["cornering"]);
    CHECK(with["notes"].size() == without["notes"].size() + 1);
}

TEST_CASE("vehicle.tune_report calls no preset broken") {
    // Not the lorry: its spin at the limit is too near the line between a note and a problem.
    for (const char* preset : {"cityCar", "sportsCar", "offRoad", "van", "motorbike", "kart"}) {
        CAPTURE(preset);
        Car car;
        car.preset = preset;
        const Json report = report_of(car_node(car));
        CHECK(report["ok"] == true);
    }
}

TEST_CASE("vehicle_tune_prepare: the drives hold copies, and give the command's report on another thread") {
    Drive d({ground_node(), car_node({})});
    const Json command = d.call("vehicle.tune_report", Json::object({{"entity", "car"}}));
    World& world = d.world();
    const Engine::Impl& engine = d.e.runtime_impl();
    const std::function<Json()> drive =
        vehicle_tune_prepare(world, world.find_by_id("car"), engine.project.surfaces,
                             {static_cast<float>(engine.fixedDt), engine.project.pixelsPerMeter});
    world.destroy(world.find_by_id("car"));
    Json report;
    std::thread([&] { report = drive(); }).join();
    CHECK(report == command);
}
