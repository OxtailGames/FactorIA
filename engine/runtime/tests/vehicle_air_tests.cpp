// M122: aeroplanes, helicopters and drones through the whole engine (docs/VEHICLES.md, "Aircraft"): terminal speed, level
// flight where the lift is the weight, the stall at its angle, the glide, hover where the thrust is the weight, take off
// and landing by a scripted pilot, a minute hands off, and the same state on every run, through a save and a rebase.
#include <doctest.h>

#include <algorithm>
#include <cmath>
#include <filesystem>
#include <fstream>
#include <string>
#include <tuple>
#include <utility>
#include <vector>

#include "fa/core/fs.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/internal/engine_impl.h"
#include "fa/scene/aircraft.h"
#include "fa/scene/components.h"
#include "fa/scene/serialize.h"
#include "fa/scene/thrust.h"
#include "fa/scene/vehicle.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

const char* kAirProject = R"({
  "format": "factoria.project/1", "name": "Air Test", "id": "com.example.air", "mainScene": "scenes/main.scene.json",
  "display": { "width": 320, "height": 180, "scaleMode": "pixelPerfect" }, "physics": { "fixedHz": 60, "pixelsPerMeter": 100 }
})";

constexpr float kG = 9.81f;

Json vec(double x, double y, double z) { return Json::array({x, y, z}); }
Json at(double x, double y, double z) { return Json::object({{"position", vec(x, y, z)}}); }

Json child(const std::string& id, Vec3 p, const Json& components, Vec3 rotation = {}) {
    Json c = components;
    c["Transform"] =
        Json::object({{"position", vec(p.x, p.y, p.z)}, {"rotation", vec(rotation.x, rotation.y, rotation.z)}});
    return Json::object({{"id", id}, {"components", c}});
}

struct Craft {
    std::string id = "plane";
    float mass = 1100.0f;
    Vec3 position{0, 500, 0};
    Vec3 size{1.2f, 1.4f, 7.0f};
    Vec3 inertiaScale{1, 1.2f, 4};
    Vec3 velocity{};
    Json aircraft = Json::object();
    Json vehicle = Json::object();
    std::vector<Json> children;

    Json node() const {
        Json body = Json::object({{"type", "dynamic"},
                                  {"mass", mass},
                                  {"linearDamping", 0},
                                  {"angularDamping", 0},
                                  {"inertiaScale", vec(inertiaScale.x, inertiaScale.y, inertiaScale.z)},
                                  {"velocity", vec(velocity.x, velocity.y, velocity.z)}});
        Json v = Json::object({{"torqueCurve", Json::array()}, {"dragArea", 0}});
        v.update(vehicle);
        Json out = Json::object(
            {{"id", id},
             {"components",
              Json::object({{"Transform", at(position.x, position.y, position.z)},
                            {"RigidBody3D", body},
                            {"Collider3D", Json::object({{"shape", "box"}, {"size", vec(size.x, size.y, size.z)}})},
                            {"Vehicle", v},
                            {"Aircraft", aircraft}})}});
        out["children"] = children;
        return out;
    }
};

Json surface(float area, float chord, float aspect, const char* control, float effect = 0.4f) {
    return Json::object(
        {{"AeroSurface",
          Json::object(
              {{"area", area}, {"chord", chord}, {"aspectRatio", aspect}, {"control", control}, {"effect", effect}})}});
}

Json wheel(float radius) {
    return Json::object(
        {{"Wheel",
          Json::object(
              {{"radius", radius}, {"suspensionFrequency", 2.0}, {"suspensionTravel", 0.2}, {"brakeTorque", 600}})}});
}

// 1100 kg, 16 m2 of wing over 11 m, cruising at 50 m/s; `engine` N of thrust, 0 = a glider.
Craft light_plane(float engine = 3500.0f) {
    Craft c;
    c.aircraft = Json::object({{"cruiseSpeed", 50}, {"dragArea", 0.5}, {"scaleHeight", 0}});
    c.children = {
        child("wingR", {2.75f, 0.4f, 0.15f}, surface(8, 1.45f, 7.5f, "roll"), {4, 0, 4}),
        child("wingL", {-2.75f, 0.4f, 0.15f}, surface(8, 1.45f, 7.5f, "roll"), {4, 0, -4}),
        child("tail", {0, 0.2f, 4.5f}, surface(3, 0.9f, 4, "pitch", 0.5f), {-2, 0, 0}),
        child("fin", {0, 0.9f, 4.5f}, surface(1.5f, 1, 2, "yaw"), {0, 0, 90}),
        child("nose", {0, -1.0f, -1.8f}, wheel(0.3f)),
        child("mainR", {1.3f, -1.0f, 0.35f}, wheel(0.3f)),
        child("mainL", {-1.3f, -1.0f, 0.35f}, wheel(0.3f)),
    };
    if (engine > 0.0f)
        c.children.push_back(child("prop", {0, 0, -3.5f},
                                   Json::object({{"Propeller", Json::object({{"medium", "air"},
                                                                             {"control", "throttle"},
                                                                             {"maxThrust", engine},
                                                                             {"zeroThrustSpeed", 120},
                                                                             {"reverse", 0},
                                                                             {"spoolTime", 1}})}})));
    return c;
}

Json rotor(const Json& fields) { return Json::object({{"Rotor", fields}}); }

Craft helicopter(Vec3 position = {0, 50, 0}) {
    Craft c;
    c.id = "heli";
    c.mass = 1200.0f;
    c.position = position;
    c.size = {1.6f, 1.8f, 5.0f};
    c.inertiaScale = {1, 1, 2};
    c.aircraft = Json::object({{"dragArea", 1.2}, {"scaleHeight", 0}});
    c.children = {
        child("main", {0, 1.6f, 0},
              rotor({{"radius", 4.5},
                     {"maxThrust", 1.6 * 1200 * 9.81},
                     {"torqueRatio", 0.08},
                     {"cyclicAngle", 8},
                     {"hubMoment", 5000},
                     {"damping", 2500},
                     {"spoolTime", 2}})),
        child("tailRotor", {0, 0.5f, 5.0f},
              rotor({{"role", "tail"}, {"radius", 0.9}, {"maxThrust", 2500}, {"spoolTime", 2}}), {0, 0, -90}),
    };
    return c;
}

Craft drone(Vec3 position = {0, 10, 0}) {
    Craft c;
    c.id = "drone";
    c.mass = 1.5f;
    c.position = position;
    c.size = {0.35f, 0.1f, 0.35f};
    c.inertiaScale = {2, 2, 2};
    c.aircraft = Json::object({{"dragArea", 0.03}, {"climbRate", 3}, {"yawRate", 120}});
    const float each = 2.2f * 1.5f * kG / 4.0f;
    const auto motor = [&](const char* spin) {
        return rotor({{"radius", 0.12},
                      {"maxThrust", each},
                      {"torqueRatio", 0.02},
                      {"spin", spin},
                      {"spoolTime", 0.1},
                      {"inflowSpeed", 25}});
    };
    c.children = {child("fl", {-0.22f, 0.06f, -0.22f}, motor("cw")), child("fr", {0.22f, 0.06f, -0.22f}, motor("ccw")),
                  child("rl", {-0.22f, 0.06f, 0.22f}, motor("ccw")), child("rr", {0.22f, 0.06f, 0.22f}, motor("cw"))};
    return c;
}

Json floor_node() {
    return Json::object(
        {{"id", "floor"},
         {"components",
          Json::object({{"Transform", at(0, -0.5, 0)},
                        {"RigidBody3D", Json::object({{"type", "static"}})},
                        {"Collider3D", Json::object({{"shape", "box"}, {"size", vec(20000, 1, 20000)}})}})}});
}

struct AirProject {
    stdfs::path dir = fs::make_temp_dir("fa_vehicle_air").value();
    AirProject(const std::string& scene, const std::string& project) {
        put("factoria.json", project);
        put("scenes/main.scene.json", scene);
    }
    ~AirProject() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    void put(const std::string& rel, const std::string& text) const {
        stdfs::create_directories((dir / rel).parent_path());
        std::ofstream(dir / rel, std::ios::binary) << text;
    }
    EngineConfig config(const std::string& jobThreads) const {
        EngineConfig c;
        c.graphics = false;  // two engines are alive at once in some cases, and one per process may draw
        c.projectDir = dir.generic_string();
        c.headless = true;
        c.hotReload = false;
        c.jobThreads = jobThreads;
        return c;
    }
};

std::string scene_text(const std::vector<Json>& entities, const Json& settings = Json::object()) {
    Json list = Json::array();
    for (const Json& e : entities) list.push_back(e);
    Json s = Json::object({{"gravity3D", vec(0, -kG, 0)}});
    s.update(settings);
    return Json::object({{"format", "factoria.scene/1"}, {"settings", s}, {"entities", list}}).dump();
}

// A running engine on a scene of `entities`.
struct Sky {
    AirProject p;
    Engine e;
    explicit Sky(const std::vector<Json>& entities, const Json& settings = Json::object(),
                 const std::string& jobThreads = {}, const std::string& project = kAirProject)
        : p(scene_text(entities, settings), project) {
        std::string err;
        REQUIRE_MESSAGE(e.init(p.config(jobThreads), nullptr, &err), err);
    }
    ~Sky() { e.shutdown(); }

    World& world() { return e.world(); }
    Entity find(const std::string& id) {
        const Entity x = world().find_by_id(id);
        REQUIRE_MESSAGE(world().alive(x), id);
        return x;
    }
    template <class T>
    T& get(const std::string& id) {
        T* c = world().get<T>(find(id));
        REQUIRE_MESSAGE(c, id);
        return *c;
    }
    Vec3 pos(const std::string& id) { return world().world_matrix(find(id)).translation(); }
    Vec3 velocity(const std::string& id) { return get<RigidBody3D>(id).velocity; }
    Vec3 axis(Vec3 local, const std::string& id) {
        const Mat4 m = world().world_matrix(find(id));
        return normalize(m.transform_point(local) - m.transform_point({0, 0, 0}));
    }
    float tilt_degrees(const std::string& id) {
        return std::acos(clamp(axis({0, 1, 0}, id).y, -1.0f, 1.0f)) * kRadToDeg;
    }
    void step(int frames = 1) { e.step(frames); }
    void seconds(float s) { e.step(static_cast<int>(s * 60.0f + 0.5f)); }
    Json call(const char* name, Json args) {
        auto r = e.commands().call(name, std::move(args));
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        return r.result;
    }
    std::string hash() {
        const Json r = call("game.state_hash", Json::object());
        REQUIRE(r.contains("hash"));
        return r.at("hash").get<std::string>();
    }
};

}  // namespace

TEST_CASE("air: it falls no faster than sqrt(2 m g / (rho Cd A)), for the body drag and for a flat surface") {
    Craft body;
    body.id = "drop";
    body.mass = 100.0f;
    body.position = {0, 5000, 0};
    body.aircraft = Json::object({{"dragArea", 1}, {"scaleHeight", 0}, {"aid", 0}});
    Craft plate = body;
    plate.id = "plate";
    plate.position.x = 50;
    plate.aircraft["dragArea"] = 0;
    plate.children = {child("sheet", {0, 0, 0}, surface(2, 1, 0, "none"))};
    Sky s({body.node(), plate.node()});
    s.seconds(20.0f);
    CHECK(-s.velocity("drop").y == doctest::Approx(std::sqrt(2 * 100 * kG / (kAirDensity * 1.0f))).epsilon(0.01));
    const float cd = surface_coefficients(s.get<AeroSurface>("sheet"), 90.0f, 0.0f).drag;
    CHECK(cd > 1.0f);
    CHECK(-s.velocity("plate").y == doctest::Approx(std::sqrt(2 * 100 * kG / (kAirDensity * cd * 2.0f))).epsilon(0.01));
}

TEST_CASE("air: a surface lifts up to its stall angle and less past it, both ways up") {
    Craft c;
    c.id = "rig";
    c.mass = 1e6f;  // so that nothing moves it and no clip applies
    c.velocity = {0, 0, -30};
    c.aircraft = Json::object({{"aid", 0}, {"dragArea", 0}, {"scaleHeight", 0}});
    const std::vector<float> angles{5, 14, 14.9f, 15.1f, 30, -14.9f, -30};
    for (std::size_t i = 0; i < angles.size(); ++i)
        c.children.push_back(child("a" + std::to_string(i), {static_cast<float>(i) * 10.0f, 0, 0},
                                   surface(2, 1, 6, "none"), {angles[i], 0, 0}));
    Sky s({c.node()}, Json::object({{"gravity3D", vec(0, 0, 0)}}));
    s.step();
    std::vector<AeroSurface> w;
    for (std::size_t i = 0; i < angles.size(); ++i) w.push_back(s.get<AeroSurface>("a" + std::to_string(i)));
    for (std::size_t i = 0; i < angles.size(); ++i) {
        CAPTURE(angles[i]);
        CHECK(w[i].angleOfAttack == doctest::Approx(angles[i]).epsilon(0.001));
        CHECK(w[i].stalled == (std::fabs(angles[i]) > 15.0f));
    }
    const float q = 0.5f * kAirDensity * 900.0f * 2.0f;
    CHECK(w[0].lift == doctest::Approx(q * surface_lift_slope(6) * 5.0f * kDegToRad).epsilon(0.01));
    CHECK(w[2].lift > w[1].lift);
    CHECK(w[2].lift > w[4].lift);
    CHECK(w[5].lift == doctest::Approx(-w[2].lift).epsilon(0.01));
    CHECK(w[6].lift == doctest::Approx(-w[4].lift).epsilon(0.01));
}

TEST_CASE("air: in level flight the lift is the weight, hands off") {
    Craft c = light_plane();
    c.velocity = {0, 0, -50};
    c.vehicle = Json::object({{"throttle", 0.75}});
    Sky s({c.node()});
    float lowest = 500, highest = 500;
    for (int i = 0; i < 60; ++i) {
        s.seconds(1.0f);
        lowest = std::min(lowest, s.pos("plane").y);
        highest = std::max(highest, s.pos("plane").y);
    }
    const Aircraft& a = s.get<Aircraft>("plane");
    MESSAGE("airspeed " << a.airspeed << " height " << lowest << " .. " << highest << " trim " << a.trim << " aoa "
                        << a.angleOfAttack);
    CHECK(highest - lowest < 40.0f);
    CHECK(std::fabs(s.velocity("plane").y) < 0.3f);
    float lift = 0;
    for (const char* id : {"wingR", "wingL", "tail"}) lift += s.get<AeroSurface>(id).lift;
    CHECK(lift == doctest::Approx(1100 * kG).epsilon(0.03));
    CHECK(s.tilt_degrees("plane") < 8.0f);
    CHECK(std::fabs(s.pos("plane").x) < 20.0f);
}

TEST_CASE("air: a glider loses height as its drag is to its lift") {
    Craft c = light_plane(0.0f);
    c.velocity = {0, -2, -40};
    c.aircraft["aid"] = 1;
    c.aircraft["pitch"] = -0.25;  // -3.75 degrees of the 15 the aid allows
    Sky s({c.node()});
    s.seconds(60.0f);
    const float y0 = s.pos("plane").y, z0 = s.pos("plane").z;
    s.seconds(10.0f);
    const float sink = y0 - s.pos("plane").y, run = z0 - s.pos("plane").z;
    float lift = 0, drag = 0;
    for (const char* id : {"wingR", "wingL", "tail", "fin"}) {
        lift += s.get<AeroSurface>(id).lift;
        drag += s.get<AeroSurface>(id).dragForce;
    }
    const float speed = s.get<Aircraft>("plane").airspeed;
    drag += 0.5f * kAirDensity * 0.5f * speed * speed;
    MESSAGE("glide 1:" << run / sink << " lift/drag " << lift / drag << " speed " << speed);
    CHECK(run / sink == doctest::Approx(lift / drag).epsilon(0.06));
}

TEST_CASE("air: a scripted pilot takes off, climbs, comes down and stops") {
    Craft c = light_plane();
    c.position = {0, 1.31f, 0};
    Sky s({floor_node(), c.node()});
    s.seconds(1.0f);
    CHECK(s.get<Wheel>("mainR").grounded);
    Vehicle& v = s.get<Vehicle>("plane");
    Aircraft& a = s.get<Aircraft>("plane");
    v.throttle = 1.0f;
    int frames = 0;
    while (a.airspeed < 36.0f && frames < 3600) s.step(), ++frames;
    REQUIRE(a.airspeed >= 36.0f);
    CHECK(std::fabs(s.pos("plane").x) < 8.0f);
    a.pitch = 0.6f;
    frames = 0;
    while (s.pos("plane").y < 60.0f && frames < 3600) s.step(), ++frames;
    MESSAGE("climbed to 60 m at " << a.airspeed << " m/s after " << frames / 60.0f << " s, z " << s.pos("plane").z);
    REQUIRE(s.pos("plane").y >= 60.0f);
    // Down on a slope of three degrees, the flare, and the brakes.
    a.pitch = -0.2f;
    v.throttle = 0.3f;
    frames = 0;
    while (s.pos("plane").y > 4.0f && frames < 9000) s.step(), ++frames;
    REQUIRE(s.pos("plane").y <= 4.0f);
    a.pitch = -0.04f;
    v.throttle = 0.1f;
    float sinking = 0.0f;
    frames = 0;
    while (!s.get<Wheel>("mainR").grounded && !s.get<Wheel>("mainL").grounded && frames < 3600) {
        sinking = -s.velocity("plane").y;
        s.step();
        ++frames;
    }
    MESSAGE("touched down sinking " << sinking << " m/s at " << a.airspeed << " m/s");
    CHECK(sinking < 3.0f);
    a.pitch = 0.0f;
    v.throttle = 0.0f;
    v.brake = 0.6f;
    frames = 0;
    while (a.airspeed > 0.5f && frames < 7200) s.step(), ++frames;
    s.seconds(2.0f);
    CHECK(a.airspeed < 0.5f);
    CHECK(s.tilt_degrees("plane") < 5.0f);
    CHECK(s.pos("plane").y == doctest::Approx(1.3f).epsilon(0.1));
}

TEST_CASE("air: the stall guard keeps a full pull under the stall, and without it the wing stalls") {
    const auto worst = [](float guard) {
        Craft c = light_plane();
        c.velocity = {0, 0, -50};
        c.vehicle = Json::object({{"throttle", 1}});
        c.aircraft.update(Json::object({{"aid", 0}, {"stallGuard", guard}, {"pitch", 1}}));
        Sky s({c.node()});
        float most = 0.0f;
        bool stalled = false;
        for (int i = 0; i < 300; ++i) {
            s.step();
            most = std::max(most, s.get<AeroSurface>("wingR").angleOfAttack);
            stalled = stalled || s.get<Aircraft>("plane").stalled;
        }
        MESSAGE("guard " << guard << ": wing up to " << most << " degrees");
        return std::make_pair(most, stalled);
    };
    CHECK_FALSE(worst(1.0f).second);
    CHECK(worst(1.0f).first < 15.0f);
    CHECK(worst(0.0f).second);
}

TEST_CASE("air: a helicopter and a drone hover a minute hands off, their thrust being their weight") {
    Sky s({helicopter().node(), drone({30, 50, 0}).node()});
    s.seconds(15.0f);
    const Vec3 heli = s.pos("heli"), small = s.pos("drone");
    float heliDrift = 0, droneDrift = 0, heliTilt = 0, droneTilt = 0, heliHigh = 0, droneHigh = 0;
    for (int i = 0; i < 60; ++i) {
        s.seconds(1.0f);
        heliDrift = std::max(heliDrift, length(s.pos("heli") - heli));
        droneDrift = std::max(droneDrift, length(s.pos("drone") - small));
        heliHigh = std::max(heliHigh, std::fabs(s.pos("heli").y - heli.y));
        droneHigh = std::max(droneHigh, std::fabs(s.pos("drone").y - small.y));
        heliTilt = std::max(heliTilt, s.tilt_degrees("heli"));
        droneTilt = std::max(droneTilt, s.tilt_degrees("drone"));
    }
    MESSAGE("heli " << heli.y << " m, drift " << heliDrift << " height " << heliHigh << " tilt " << heliTilt
                    << "; drone " << small.y << " m, drift " << droneDrift << " height " << droneHigh << " tilt "
                    << droneTilt);
    CHECK(heliDrift < 3.0f);
    CHECK(droneDrift < 1.0f);
    CHECK(heliHigh < 0.3f);
    CHECK(droneHigh < 0.2f);
    CHECK(heliTilt < 6.0f);
    CHECK(droneTilt < 2.0f);
    CHECK(length(s.velocity("heli")) < 0.2f);
    CHECK(s.get<Rotor>("main").thrust == doctest::Approx(1200 * kG).epsilon(0.02));
    float four = 0;
    for (const char* id : {"fl", "fr", "rl", "rr"}) four += s.get<Rotor>(id).thrust;
    CHECK(four == doctest::Approx(1.5f * kG).epsilon(0.01));
    CHECK(std::fabs(std::atan2(s.axis({0, 0, -1}, "heli").x, -s.axis({0, 0, -1}, "heli").z)) < 0.1f);
}

TEST_CASE("air: a helicopter takes off, flies forward, turns, and lands") {
    Sky s({floor_node(), helicopter({0, 0.9f, 0}).node()});
    s.seconds(3.0f);
    CHECK(s.get<Rotor>("main").thrust == 0.0f);
    Aircraft& a = s.get<Aircraft>("heli");
    Vehicle& v = s.get<Vehicle>("heli");
    a.climb = 1.0f;
    int frames = 0;
    while (s.pos("heli").y < 25.0f && frames < 1800) s.step(), ++frames;
    REQUIRE(s.pos("heli").y >= 25.0f);
    a.climb = 0.0f;
    a.pitch = -0.5f;
    s.seconds(10.0f);
    MESSAGE("forward " << -s.velocity("heli").z << " m/s, tilt " << s.tilt_degrees("heli"));
    CHECK(-s.velocity("heli").z > 10.0f);
    CHECK(std::fabs(s.pos("heli").y - 25.0f) < 4.0f);
    a.pitch = 0.0f;
    s.seconds(15.0f);
    CHECK(length(s.velocity("heli")) < 1.0f);
    v.steer = 0.5f;
    s.seconds(2.0f);
    const Vec3 f = s.axis({0, 0, -1}, "heli");
    CHECK(std::atan2(f.x, -f.z) > 0.5f);
    v.steer = 0.0f;
    a.climb = -1.0f;
    float sinking = 0.0f;
    frames = 0;
    while (s.pos("heli").y > 0.95f && frames < 3600) {
        sinking = -s.velocity("heli").y;
        s.step();
        ++frames;
    }
    s.seconds(4.0f);
    MESSAGE("touched down sinking " << sinking << " m/s");
    CHECK(sinking < 1.5f);
    CHECK(s.pos("heli").y == doctest::Approx(0.9f).epsilon(0.05));
    CHECK(s.tilt_degrees("heli") < 3.0f);
    CHECK(s.get<Rotor>("main").thrust == 0.0f);
}

TEST_CASE("air: a huge wing or rotor on a light body does not blow up") {
    Craft c;
    c.id = "kite";
    c.mass = 0.5f;
    c.size = {0.3f, 0.1f, 0.3f};
    c.inertiaScale = {1, 1, 1};
    c.velocity = {5, -3, -40};
    c.aircraft = Json::object({{"aid", 0}, {"dragArea", 500}});
    c.children = {child("big", {2, 0, 3}, surface(200, 5, 4, "none"), {30, 10, 40}),
                  child("fin", {-1, 2, -3}, surface(100, 5, 2, "none"), {0, 0, 90}),
                  child("fan", {0, 1, 0}, rotor({{"maxThrust", 50}, {"damping", 1e6}, {"spoolTime", 0}}))};
    Sky s({c.node()});
    for (int i = 0; i < 600; ++i) {
        s.step();
        const Vec3 v = s.velocity("kite"), w = s.get<RigidBody3D>("kite").angularVelocity;
        REQUIRE(std::isfinite(v.x + v.y + v.z + w.x + w.y + w.z));
        REQUIRE(length(v) < 60.0f);
    }
}

TEST_CASE("air: a car steps the same to the last bit with an aircraft flying beside it") {
    const Json car = [] {
        Json node = Json::object(
            {{"id", "car"},
             {"components", Json::object({{"Transform", at(200, 0.75, 0)},
                                          {"RigidBody3D", Json::object({{"type", "dynamic"}, {"mass", 1200}})},
                                          {"Collider3D", Json::object({{"shape", "box"}, {"size", vec(1.8, 0.6, 4)}})},
                                          {"Vehicle", Json::object({{"throttle", 0.7}, {"steer", 0.2}})}})}});
        Json wheels = Json::array();
        for (const auto& [id, x, z] : {std::tuple{"fl", -0.8, -1.3}, std::tuple{"fr", 0.8, -1.3},
                                       std::tuple{"rl", -0.8, 1.3}, std::tuple{"rr", 0.8, 1.3}})
            wheels.push_back(child(id, {static_cast<float>(x), -0.35f, static_cast<float>(z)}, wheel(0.32f)));
        node["children"] = wheels;
        return node;
    }();
    const auto run = [&](bool flying) {
        std::vector<Json> entities{floor_node(), car};
        if (flying) entities.push_back(helicopter().node());
        Sky s(entities);
        s.seconds(5.0f);
        const Vec3 p = s.pos("car"), v = s.velocity("car"), w = s.get<RigidBody3D>("car").angularVelocity;
        return std::vector<float>{p.x, p.y, p.z, v.x, v.y, v.z, w.x, w.y, w.z};
    };
    const std::vector<float> alone = run(false);
    CHECK(std::fabs(alone[2]) > 5.0f);
    CHECK(run(true) == alone);
}

TEST_CASE("air: the same state on every run, with any job threads, and through a save") {
    const auto scene = [] {
        Craft p = light_plane();
        p.velocity = {0, 0, -50};
        p.vehicle = Json::object({{"throttle", 0.8}, {"steer", 0.1}});
        p.aircraft["roll"] = 0.3;
        Craft h = helicopter({60, 50, 0});
        h.aircraft["pitch"] = -0.2;
        return std::vector<Json>{p.node(), h.node(), drone({-30, 10, 0}).node()};
    };
    const auto run = [&](const std::string& threads) {
        Sky s(scene(), Json::object(), threads);
        s.seconds(5.0f);
        return s.hash();
    };
    const std::string base = run("1");
    CHECK(run("8") == base);
    CHECK(run("0") == base);

    Sky s(scene());
    s.seconds(2.0f);
    const Json saved = save_scene(s.world());
    Sky other(std::vector<Json>{});
    REQUIRE(other.e.load_scene_json_now(saved, "saved").empty());
    CHECK(other.get<Aircraft>("plane").trim == doctest::Approx(s.get<Aircraft>("plane").trim).epsilon(0.01));
    CHECK(other.get<Rotor>("main").speed == doctest::Approx(s.get<Rotor>("main").speed));
    s.seconds(3.0f);
    other.seconds(3.0f);
    CHECK(length(other.pos("plane") - s.pos("plane")) < 1.0f);
    CHECK(length(other.pos("heli") - s.pos("heli")) < 0.5f);
    CHECK(length(other.pos("drone") - s.pos("drone")) < 0.2f);
}

TEST_CASE("air: a floating origin rebase at height changes neither the air nor the height held") {
    const std::string project = R"({
      "format": "factoria.project/1", "name": "Air Test", "id": "com.example.air", "mainScene": "scenes/main.scene.json",
      "physics": { "fixedHz": 60 }, "world": { "floatingOrigin": { "enabled": true, "threshold": 100000, "step": 64 } }
    })";
    Craft h = helicopter({0, 1000, 0});
    h.aircraft.erase("scaleHeight");
    Sky s({h.node()}, Json::object(), {}, project);
    s.seconds(15.0f);
    const float height = s.get<Aircraft>("heli").altitude;
    CHECK(height == doctest::Approx(1000.0f).epsilon(0.01));
    s.call("world.rebase", {{"entity", "heli"}});
    CHECK(std::fabs(s.pos("heli").y) <= 32.0f);
    s.seconds(5.0f);
    CHECK(s.get<Aircraft>("heli").altitude == doctest::Approx(height).epsilon(0.0005));
    CHECK(length(s.velocity("heli")) < 0.3f);
    CHECK(s.get<Rotor>("main").thrust == doctest::Approx(1200 * kG).epsilon(0.02));
}

TEST_CASE("air: vehicle.info and vehicle.set speak of an aircraft") {
    Sky s({floor_node(), helicopter({0, 0.9f, 0}).node()});
    s.seconds(1.0f);
    Json info = s.call("vehicle.info", {{"entity", "heli"}});
    CHECK(info.value("kind", "") == "aircraft");
    CHECK(info.value("why", Json::array()).dump().find("takes off") != std::string::npos);
    CHECK(info.value("rotors", Json::array()).size() == 2);
    s.call("vehicle.set", {{"entity", "heli"}, {"climb", 1}, {"engine", true}});
    CHECK(s.get<Aircraft>("heli").climb == 1.0f);
    s.seconds(6.0f);
    CHECK(s.pos("heli").y > 3.0f);
    info = s.call("vehicle.info", {{"entity", "heli"}});
    CHECK(info.value("why", Json::array()).empty());
    CHECK(info.value("altitude", 0.0) > 3.0);
    s.call("vehicle.set", {{"entity", "heli"}, {"pitch", 2}});
    CHECK(s.get<Aircraft>("heli").pitch == 1.0f);
    const auto report = s.call("vehicle.tune_report", {{"entity", "heli"}});
    CHECK(report.value("findings", Json::array()).dump().find("Aircraft") != std::string::npos);
}

TEST_CASE("air: input actions fly it, and vehicle.set says which inputs a device overwrites") {
    const std::string project = R"({
      "format": "factoria.project/1", "name": "Air Test", "id": "com.example.air", "mainScene": "scenes/main.scene.json",
      "physics": { "fixedHz": 60 },
      "input": { "actions": { "up": ["W"], "flaps": ["F"] } }
    })";
    Craft c = light_plane();
    c.velocity = {0, 0, -50};
    c.aircraft["inputActions"] = Json::object({{"pitchUp", "up"}, {"flapsDown", "flaps"}});
    Sky s({c.node()}, Json::object(), {}, project);
    s.seconds(1.0f);
    const float height = s.pos("plane").y;
    s.call("game.input", {{"action", "flaps"}, {"down", true}});
    s.step(2);
    CHECK(s.get<Aircraft>("plane").flaps == 0.5f);  // one press, half way
    s.call("game.input", {{"action", "up"}, {"down", true}});
    s.seconds(3.0f);
    CHECK(s.get<Aircraft>("plane").pitch == 1.0f);
    CHECK(s.pos("plane").y > height + 10.0f);
    const Json set = s.call("vehicle.set", {{"entity", "plane"}, {"pitch", -1}, {"roll", 0}});
    CHECK(set["overridden"] == Json::array({"pitch"}));
}

TEST_CASE("air: arcade mode turns the nose to where the player points") {
    Craft c = light_plane();
    c.velocity = {0, 0, -50};
    c.aircraft["arcade"] = true;
    c.aircraft["aimYaw"] = 90;
    c.aircraft["aimPitch"] = 0;
    Sky s({c.node()});
    s.seconds(20.0f);
    const Vec3 nose = s.axis({0, 0, -1}, "plane");
    CHECK(nose.x > 0.95f);  // yaw 90 = towards +X
    CHECK(std::fabs(nose.y) < 0.15f);
}

TEST_CASE("air: the scene's wind is what the wings feel") {
    Craft c = light_plane(0);
    c.position = {0, 1.33f, 0};
    Sky s({floor_node(), c.node()}, Json::object({{"wind", vec(0, 0, 12)}}));
    s.call("vehicle.set", {{"entity", "plane"}, {"brake", 1}});
    s.seconds(2.0f);
    CHECK(s.get<Aircraft>("plane").airspeed == doctest::Approx(12.0f).epsilon(0.1));
}

TEST_CASE("air: with the engine off the rotor autorotates, and the aid flares to land") {
    Craft h = helicopter({0, 300, 0});
    h.aircraft["engine"] = false;
    Sky s({floor_node(), h.node()});
    for (const char* id : {"main", "tailRotor"}) s.get<Rotor>(id).speed = 1.0f;
    s.seconds(8.0f);
    CHECK(s.get<Rotor>("main").speed > 0.8f);
    CHECK(s.velocity("heli").y < -10.0f);
    CHECK(s.velocity("heli").y > -22.0f);  // without the disc it would be falling at 70
    float worst = 0.0f;
    for (int i = 0; i < 60 * 30; ++i) {
        const float before = s.velocity("heli").y;
        s.step();
        if (s.pos("heli").y < 3.0f) worst = std::max(worst, -before);
        if (s.pos("heli").y < 1.5f && std::fabs(s.velocity("heli").y) < 0.05f) break;
    }
    MESSAGE("autorotation: at most ", worst, " m/s in the last 2 m");
    CHECK(s.pos("heli").y < 1.5f);
    CHECK(worst < 10.0f);
}

TEST_CASE("air: with flaps down the stall guard still keeps a full pull under the stall") {
    const auto worst = [](float guard) {
        Craft c = light_plane();
        c.velocity = {0, 0, -45};
        c.vehicle = Json::object({{"throttle", 1}});
        c.aircraft.update(Json::object({{"aid", 0}, {"stallGuard", guard}, {"pitch", 1}, {"flaps", 1}}));
        for (const int wing : {0, 1}) c.children[std::size_t(wing)]["components"]["AeroSurface"]["control"] = "flaps";
        Sky s({c.node()});
        bool stalled = false;
        for (int i = 0; i < 300; ++i) {
            s.step();
            stalled = stalled || s.get<AeroSurface>("wingR").stalled;
        }
        return stalled;
    };
    CHECK_FALSE(worst(1.0f));
    CHECK(worst(0.0f));
}

TEST_CASE("air: a car with a spoiler stays a car for vehicle.info") {
    Json node = Json::object(
        {{"id", "car"},
         {"components", Json::object({{"Transform", at(0, 0.75, 0)},
                                      {"RigidBody3D", Json::object({{"type", "dynamic"}, {"mass", 1200}})},
                                      {"Collider3D", Json::object({{"shape", "box"}, {"size", vec(1.8, 0.6, 4)}})},
                                      {"Vehicle", Json::object({{"throttle", 1}, {"handbrake", 1}})}})}});
    Json parts = Json::array();
    for (const auto& [id, x, z] : {std::tuple{"fl", -0.8, -1.3}, std::tuple{"fr", 0.8, -1.3},
                                   std::tuple{"rl", -0.8, 1.3}, std::tuple{"rr", 0.8, 1.3}})
        parts.push_back(child(id, {static_cast<float>(x), -0.35f, static_cast<float>(z)}, wheel(0.32f)));
    parts.push_back(child("spoiler", {0, 0.5f, 2}, surface(0.6f, 0.3f, 4, "none")));
    node["children"] = parts;
    Sky s({floor_node(), node});
    s.seconds(1.0f);
    const Json info = s.call("vehicle.info", {{"entity", "car"}});
    CHECK(info.value("kind", "") != "aircraft");
    CHECK(info.value("why", Json::array()).dump().find("handbrake") != std::string::npos);
    CHECK(info.value("surfaces", Json::array()).size() == 1);
}

TEST_CASE("air: a hovercraft with a fin stays a hovercraft for vehicle.info") {
    Json node = Json::object(
        {{"id", "hover"},
         {"components", Json::object({{"Transform", at(0, 1, 0)},
                                      {"RigidBody3D", Json::object({{"type", "dynamic"}, {"mass", 1200}})},
                                      {"Collider3D", Json::object({{"shape", "box"}, {"size", vec(2.4, 0.6, 4.6)}})},
                                      {"HoverCushion", Json::object()},
                                      {"Vehicle", Json::object({{"kind", "hovercraft"}})}})}});
    node["children"] = Json::array({child("fin", {0, 0.8f, 2}, surface(0.6f, 0.5f, 1, "none"))});
    Sky s({floor_node(), node});
    s.seconds(1.0f);
    const Json info = s.call("vehicle.info", {{"entity", "hover"}});
    CHECK(info.value("kind", "") == "hovercraft");
    CHECK(info.contains("cushion"));
    CHECK(info.value("surfaces", Json::array()).size() == 1);
}

TEST_CASE("air: a helicopter moved in the air keeps its rotors turning, and a visual keeps the yaw it was given") {
    Sky s({helicopter().node()});
    s.seconds(5.0f);
    s.call("vehicle.set", {{"entity", "heli"}, {"position", vec(0, 200, 0)}});
    CHECK(s.get<Rotor>("main").speed > 0.95f);
    s.seconds(1.0f);
    CHECK(s.pos("heli").y > 199.0f);

    Craft parked = helicopter({0, 0.9f, 0});
    parked.aircraft["engine"] = false;
    parked.children[0]["components"]["Rotor"]["visual"] = "blades";
    parked.children.push_back(child("blades", {0, 1.6f, 0}, Json::object(), {0, 30, 0}));
    Sky still({floor_node(), parked.node()});
    still.seconds(1.0f);
    CHECK(std::fabs(still.get<Transform>("blades").rotation.y - 30.0f) < 0.1f);  // not put back to the rotor's angle
}

TEST_CASE("air: a load slung under a helicopter is not the ground") {
    Craft h = helicopter({0, 200, 0});
    const Json load = Json::object(
        {{"id", "load"},
         {"components", Json::object({{"Transform", at(0, 197, 0)},
                                      {"RigidBody3D", Json::object({{"type", "dynamic"}, {"mass", 50}})},
                                      {"Collider3D", Json::object({{"shape", "box"}, {"size", vec(1, 1, 1)}})},
                                      {"Joint3D", Json::object({{"type", "distance"}, {"connected", "heli"}})}})}});
    Sky s({h.node(), load});
    s.seconds(2.0f);
    s.call("vehicle.set", {{"entity", "heli"}, {"climb", -1}});
    s.seconds(3.0f);
    CHECK(s.velocity("heli").y < -2.5f);  // taken for the ground, the load would hold it to about -1
}

TEST_CASE("air: what a broken joint let go of is ground again") {
    Craft h = helicopter({0, 21, 0});
    const Json tower = Json::object(
        {{"id", "tower"},
         {"components",
          Json::object({{"Transform", at(0, 10, 0)},
                        {"RigidBody3D", Json::object({{"type", "dynamic"}, {"mass", 50000}})},
                        {"Collider3D", Json::object({{"shape", "box"}, {"size", vec(8, 20, 8)}})},
                        {"Joint3D", Json::object({{"type", "distance"}, {"connected", "heli"}, {"broken", true}})}})}});
    Sky s({floor_node(), tower, h.node()});
    s.call("vehicle.set", {{"entity", "heli"}, {"climb", 1}});
    for (int i = 0; i < 1200 && s.pos("heli").y < 26.0f; ++i) s.step();
    REQUIRE(s.pos("heli").y >= 26.0f);
    s.call("vehicle.set", {{"entity", "heli"}, {"climb", -1}});
    for (int i = 0; i < 1200 && s.pos("heli").y > 21.5f; ++i) s.step();
    CHECK(s.velocity("heli").y < -0.3f);
    CHECK(s.velocity("heli").y > -2.0f);  // the floor, 20 m further down, would let it come down faster
}
