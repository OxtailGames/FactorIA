// Tracked vehicles and hovercraft driving through the whole engine (docs/VEHICLES.md, "Tracked vehicles" and
// "Hovercraft"), headless.
#include <doctest.h>

#include <algorithm>
#include <array>
#include <cmath>
#include <cstring>
#include <filesystem>
#include <fstream>
#include <string>
#include <vector>

#include "fa/core/fs.h"
#include "fa/physics/physics.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/vehicle_presets.h"
#include "fa/runtime/vehicle_tune.h"
#include "fa/scene/components.h"
#include "fa/scene/ground_fx.h"
#include "fa/scene/hover.h"
#include "fa/scene/serialize.h"
#include "fa/scene/tracks.h"
#include "fa/scene/vehicle.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

constexpr float kTurn = 6.2831853f;

const char* kProject = R"({
  "format": "factoria.project/1", "name": "Tracks Test", "id": "com.example.tracks", "mainScene": "scenes/main.scene.json",
  "display": { "width": 320, "height": 180, "scaleMode": "pixelPerfect" }, "physics": { "fixedHz": 60, "pixelsPerMeter": 100 }
})";

Json vec(double x, double y, double z) { return Json::array({x, y, z}); }

Json node(const std::string& id, const Json& components, const Json& children = Json::array()) {
    return Json::object({{"id", id}, {"components", components}, {"children", children}});
}

Json transform(Vec3 position, Vec3 rotation = {}) {
    return Json::object(
        {{"position", vec(position.x, position.y, position.z)}, {"rotation", vec(rotation.x, rotation.y, rotation.z)}});
}

// A tracked vehicle of a preset, its origin on the ground under its middle; "<id>_0"... are its wheels, left then right.
Json tank_node(const std::string& id, const std::string& preset, Vec3 position = {}, Vec3 rotation = {},
               double massRatio = 1.0) {
    const VehiclePreset* p = find_vehicle_preset(preset);
    REQUIRE(p != nullptr);
    const VehicleTuning tuning = vehicle_tuning(*p, *find_vehicle_feel("balanced"), massRatio, 1.0);
    const double low = p->clearance, high = 1.6, middle = 0.5 * (low + high);
    Json components = Json::object({{"Transform", transform(position, rotation)},
                                    {"RigidBody3D", Json::object({{"type", "dynamic"},
                                                                  {"mass", p->mass * massRatio},
                                                                  {"linearDamping", 0},
                                                                  {"angularDamping", 0},
                                                                  {"centerOfMass", vec(0, p->comHeight - middle, 0)}})},
                                    {"Collider3D", Json::object({{"shape", "box"},
                                                                 {"size", vec(p->size.x, high - low, p->size.z)},
                                                                 {"offset", vec(0, middle, 0)}})},
                                    {"Vehicle", tuning.vehicle},
                                    {"Tracks", p->tracks}});
    Json wheels = Json::array();
    int n = 0;
    for (std::size_t axle = 0; axle < p->axles.size(); ++axle)
        for (int side = 0; side < 2; ++side, ++n) {
            Json wheel = axle == 0 ? tuning.front : tuning.rear;
            wheel["radius"] = p->wheelRadius;
            wheel["width"] = p->wheelWidth;
            const Vec3 at{(side == 0 ? -0.5f : 0.5f) * p->track, p->wheelRadius, p->axles[axle]};
            wheels.push_back(
                node(id + "_" + std::to_string(n), Json::object({{"Transform", transform(at)}, {"Wheel", wheel}})));
        }
    return node(id, components, wheels);
}

// The light hovercraft preset, its origin at the bottom of the hull.
Json craft_node(const std::string& id, Vec3 position, double massRatio = 1.0) {
    const BoatPreset* p = find_boat_preset("hovercraft");
    REQUIRE(p != nullptr);
    Json fan = p->propellers.front().fields;
    // As vehicle.create does: the hull floats at the preset's draught whatever it weighs.
    Json buoyancy = p->buoyancy, points = Json::array();
    for (const Vec3& at : p->points) points.push_back(vec(at.x * p->size.x, at.y * p->size.y, at.z * p->size.z));
    buoyancy["points"] = points;
    buoyancy["volume"] = p->mass * massRatio / (1000.0 * p->draft);
    fan["maxThrust"] = fan["maxThrust"].get<double>() * massRatio;
    Json components = Json::object(
        {{"Transform", transform(position)},
         {"RigidBody3D", Json::object({{"type", "dynamic"},
                                       {"mass", p->mass * massRatio},
                                       {"linearDamping", 0},
                                       {"angularDamping", 0},
                                       {"centerOfMass", vec(0, p->comHeight - 0.3, 0)}})},
         {"Collider3D",
          Json::object({{"shape", "box"}, {"size", vec(p->size.x, 0.6, p->size.z)}, {"offset", vec(0, 0.3, 0)}})},
         {"Buoyancy", buoyancy},
         {"Vehicle", Json::object({{"kind", "hovercraft"}})},
         {"HoverCushion", p->cushion}});
    return node(id, components,
                Json::array({node(id + "_fan",
                                  Json::object({{"Transform", transform({0, 0.75f, 2.07f})}, {"Propeller", fan}}))}));
}

// A static box; the ground's top passes through the origin, tilted `slope` degrees so that -Z is uphill.
Json block(const std::string& id, Vec3 size, Vec3 position, float slope = 0.0f) {
    return node(
        id, Json::object({{"Transform", transform(position, {slope, 0, 0})},
                          {"Collider3D", Json::object({{"shape", "box"}, {"size", vec(size.x, size.y, size.z)}})}}));
}

Json ground_node(float slope = 0.0f) {
    const float a = slope * kTurn / 360.0f;
    return block("ground", {4000, 1, 4000}, {0, -0.5f * std::cos(a), -0.5f * std::sin(a)}, slope);
}

Json lake() {
    return node(
        "lake",
        Json::object(
            {{"Transform", Json::object()},
             {"Water", Json::object({{"shape", "plane"}, {"size", Json::array({4000, 4000})}, {"waveHeight", 0}})}}));
}

struct Project {
    stdfs::path dir = fs::make_temp_dir("fa_vehicle_tracks").value();
    explicit Project(const std::vector<Json>& entities) {
        Json list = Json::array();
        for (const Json& e : entities) list.push_back(e);
        put("factoria.json", kProject);
        put("scenes/main.scene.json", Json::object({{"format", "factoria.scene/1"},
                                                    {"settings", Json::object({{"gravity3D", vec(0, -9.81, 0)}})},
                                                    {"entities", list}})
                                          .dump());
    }
    ~Project() {
        std::error_code ec;
        stdfs::remove_all(dir, ec);
    }
    void put(const std::string& rel, const std::string& text) const {
        stdfs::create_directories((dir / rel).parent_path());
        std::ofstream(dir / rel, std::ios::binary) << text;
    }
};

struct Field {
    Project p;
    Engine e;
    explicit Field(const std::vector<Json>& entities, const std::string& jobThreads = {}, bool graphics = false)
        : p(entities) {
        EngineConfig c;
        c.projectDir = p.dir.generic_string();
        c.headless = true;
        c.graphics = graphics;
        c.hotReload = false;
        c.jobThreads = jobThreads;
        std::string err;
        REQUIRE_MESSAGE(e.init(c, nullptr, &err), err);
    }
    ~Field() { e.shutdown(); }

    World& world() { return e.world(); }
    Entity find(const std::string& id) {
        const Entity x = world().find_by_id(id);
        REQUIRE_MESSAGE(world().alive(x), id);
        return x;
    }
    Vehicle& car(const std::string& id = "tank") { return *world().get<Vehicle>(find(id)); }
    RigidBody3D& body(const std::string& id = "tank") { return *world().get<RigidBody3D>(find(id)); }
    HoverCushion& cushion(const std::string& id = "craft") { return *world().get<HoverCushion>(find(id)); }
    Vec3 pos(const std::string& id = "tank") { return world().world_matrix(find(id)).translation(); }
    Vec3 axis(Vec3 local, const std::string& id = "tank") {
        const Mat4 m = world().world_matrix(find(id));
        return normalize(m.transform_point(local) - m.transform_point({0, 0, 0}));
    }
    float heading(const std::string& id = "tank") {  // radians to the right of -Z
        const Vec3 f = axis({0, 0, -1}, id);
        return std::atan2(f.x, -f.z);
    }
    // Steps `seconds` and returns the radians the heading turned, to the right.
    float turn(float seconds, const std::string& id = "tank") {
        float turned = 0.0f, last = heading(id);
        for (int i = 0; i < static_cast<int>(seconds * 60.0f + 0.5f); ++i) {
            e.step(1);
            const float now = heading(id);
            turned += std::remainder(now - last, kTurn);
            last = now;
        }
        return turned;
    }
    void seconds(float s) { e.step(static_cast<int>(s * 60.0f + 0.5f)); }
    Json call(const char* name, Json args) {
        auto r = e.commands().call(name, std::move(args));
        REQUIRE_MESSAGE(r.ok, r.error.dump());
        return r.result;
    }
    std::string hash() { return call("game.state_hash", Json::object())["hash"].get<std::string>(); }
};

float flat_distance(Vec3 a, Vec3 b) { return std::hypot(a.x - b.x, a.z - b.z); }

}  // namespace

TEST_CASE("tracked: it parks, sleeps and drives in a straight line") {
    for (const std::string preset : {"tank", "excavator"}) {
        CAPTURE(preset);
        Field f({ground_node(), tank_node("tank", preset)});
        f.seconds(3.0f);
        const Vec3 parked = f.pos();
        CHECK(f.axis({0, 1, 0}).y > 0.999f);
        CHECK(f.e.physics().sleeping3d(f.find("tank")));
        f.seconds(10.0f);
        CHECK(flat_distance(f.pos(), parked) < 0.02f);

        f.car().throttle = 1.0f;
        f.seconds(8.0f);
        const float gone = parked.z - f.pos().z;
        CHECK(gone > 8.0f);
        CHECK(std::fabs(f.pos().x - parked.x) < 0.01f * gone);
        CHECK(std::fabs(f.heading()) < 0.02f);
        const Json info = f.call("vehicle.info", {{"entity", "tank"}});
        CHECK(info.at("kind") == "tracked");
        CHECK(info.at("tracks").at("leftWheels") == info.at("tracks").at("rightWheels"));

        f.car().throttle = 0.0f;
        f.car().brake = 1.0f;
        for (int i = 0; i < 600 && f.car().speed > 0.2f; ++i) f.e.step(1);
        CHECK(f.car().speed <= 0.2f);
    }
}

TEST_CASE("tracked: it turns on the spot without drifting, and by the difference of its tracks on the move") {
    for (const std::string preset : {"tank", "excavator"}) {
        CAPTURE(preset);
        Field f({ground_node(), tank_node("tank", preset)});
        f.seconds(2.0f);
        const Vec3 start = f.pos();
        const float length = find_vehicle_preset(preset)->size.z;
        f.car().steer = 1.0f;
        float turned = 0.0f, worst = 0.0f;
        for (int i = 0; i < 60 && turned < 2.0f * kTurn; ++i) {
            turned += f.turn(1.0f);
            worst = std::max(worst, flat_distance(f.pos(), start));
        }
        MESSAGE("turned ", turned / kTurn, " turns, drifted ", worst, " m");
        CHECK(turned >= 2.0f * kTurn);
        CHECK(worst < 0.02f * length);

        f.car().steer = 0.0f;
        f.car().throttle = 1.0f;
        f.seconds(5.0f);
        f.car().steer = -0.5f;
        CHECK(f.turn(4.0f) < -0.5f);  // to the left
        CHECK(f.car().speed > 1.0f);
        CHECK(f.axis({0, 1, 0}).y > 0.99f);
    }
}

TEST_CASE("tracked: braking one side turns it") {
    Json tank = tank_node("tank", "tank");
    tank["components"]["Tracks"]["steering"] = "brake";
    Field f({ground_node(), tank});
    f.seconds(2.0f);
    f.car().throttle = 1.0f;
    f.seconds(6.0f);
    f.car().steer = 1.0f;
    CHECK(f.turn(4.0f) > 0.3f);
}

TEST_CASE("tracked: it climbs a step") {
    Field f({ground_node(), block("step", {12, 0.35f, 8}, {0, 0.175f, -12}), tank_node("tank", "tank")});
    f.seconds(2.0f);
    f.car().throttle = 0.7f;
    float highest = 0.0f;
    for (int i = 0; i < 60 * 20 && f.pos().z > -24.0f; ++i) {
        f.e.step(1);
        highest = std::max(highest, f.pos().y);
    }
    CHECK(f.pos().z <= -24.0f);
    CHECK(highest > 0.25f);
    CHECK(f.axis({0, 1, 0}).y > 0.99f);
}

TEST_CASE("tracked: it climbs a 30 degree slope and stays where it is parked on it") {
    Field f({ground_node(30), tank_node("tank", "tank", {}, {30, 0, 0})});
    f.seconds(3.0f);
    const Vec3 start = f.pos();
    f.seconds(20.0f);
    CHECK(length(f.pos() - start) < 0.05f);

    f.car().throttle = 1.0f;
    f.seconds(10.0f);
    MESSAGE("climbed ", f.pos().y - start.y, " m of height");
    CHECK(f.pos().y - start.y > 4.0f);
    CHECK(std::fabs(f.pos().x - start.x) < 1.0f);

    f.car().throttle = 0.0f;
    f.car().handbrake = 1.0f;
    f.seconds(4.0f);
    f.car().handbrake = 0.0f;
    f.seconds(1.0f);
    const Vec3 stopped = f.pos();
    f.seconds(30.0f);
    CHECK(length(f.pos() - stopped) < 0.05f);
}

TEST_CASE("tracked: stable at a tenth and ten times the mass") {
    for (const double ratio : {0.1, 10.0}) {
        CAPTURE(ratio);
        Field f({ground_node(), tank_node("tank", "tank", {}, {}, ratio)});
        f.seconds(3.0f);
        CHECK(f.axis({0, 1, 0}).y > 0.999f);
        CHECK(length(f.body().velocity) < 0.05f);
        f.car().throttle = 1.0f;
        f.seconds(5.0f);
        CHECK(f.car().speed > 1.0f);
        f.car().steer = 1.0f;
        CHECK(f.turn(3.0f) > 0.3f);
        CHECK(f.axis({0, 1, 0}).y > 0.99f);
        CHECK(length(f.body().angularVelocity) < 200.0f);
        CHECK(std::fabs(f.pos().y) < 0.5f);
    }
}

TEST_CASE("tracked: a car beside a tank steps bit-identical to a car alone") {
    const auto run = [](bool withTank) {
        std::vector<Json> entities{ground_node()};
        // A car made of the tank's parts without its Tracks: it uses nothing of them.
        Json car = tank_node("car", "tank", {100, 0, 0});
        car["components"].erase("Tracks");
        entities.push_back(car);
        if (withTank) entities.push_back(tank_node("tank", "tank"));
        Field f(entities, "0");
        f.seconds(1.0f);
        f.car("car").throttle = 0.6f;
        f.car("car").steer = 0.3f;
        if (withTank) f.car("tank").steer = 1.0f;
        f.seconds(4.0f);
        const Vec3 p = f.pos("car"), v = f.body("car").velocity;
        return std::vector<float>{p.x, p.y, p.z, v.x, v.y, v.z, f.heading("car"), f.car("car").rpm};
    };
    const std::vector<float> alone = run(false), beside = run(true);
    REQUIRE(alone.size() == beside.size());
    CHECK(std::memcmp(alone.data(), beside.data(), alone.size() * sizeof(float)) == 0);
}

TEST_CASE("tracked and hovercraft: the same state hash with 0, 1 and 8 job threads, and a save goes on") {
    const std::vector<Json> entities{ground_node(), tank_node("tank", "tank"),
                                     tank_node("digger", "excavator", {12, 0, 0}), craft_node("craft", {-12, 0.4f, 0})};
    const auto drive = [](Field& f) {
        f.car("tank").throttle = 0.8f;
        f.car("tank").steer = 0.4f;
        f.car("digger").steer = -1.0f;
        f.car("craft").throttle = 0.7f;
        f.car("craft").steer = 0.5f;
    };
    const auto run = [&](const char* threads) {
        Field f(entities, threads);
        f.seconds(1.0f);
        drive(f);
        std::vector<std::string> hashes;
        for (int i = 0; i < 12; ++i) {
            f.e.step(10);
            hashes.push_back(f.hash());
        }
        return hashes;
    };
    const std::vector<std::string> base = run("0");
    CHECK(base.front() != base.back());
    CHECK(run("1") == base);
    CHECK(run("8") == base);

    Field f(entities);
    f.seconds(1.0f);
    drive(f);
    f.seconds(4.0f);
    const Json saved = save_scene(f.world());
    Field other({ground_node()});
    REQUIRE(other.e.load_scene_json_now(saved, "saved").empty());
    CHECK(other.cushion().inflation == doctest::Approx(f.cushion().inflation));
    f.seconds(1.0f);
    other.seconds(1.0f);
    for (const char* id : {"tank", "digger", "craft"}) {
        CAPTURE(id);
        CHECK(flat_distance(other.pos(id), f.pos(id)) < 0.6f);
        CHECK(other.axis({0, 1, 0}, id).y > 0.98f);
    }
}

TEST_CASE("tracked: the belt is drawn only with a renderer and is no entity of the scene") {
    Field headless({ground_node(), tank_node("tank", "tank")});
    headless.seconds(1.0f);
    CHECK(headless.world().ground_fx().belts.empty());

    Field drawn({ground_node(), tank_node("tank", "tank")}, {}, true);
    if (!drawn.e.renderer()) {
        MESSAGE("no GPU on this machine: the drawn belt was not checked");
        return;
    }
    drawn.seconds(2.0f);
    const std::size_t entities = save_scene(drawn.world()).at("entities").size();
    const GroundFx& fx = drawn.world().ground_fx();
    REQUIRE(fx.belts.size() == 2);
    REQUIRE(fx.belts[0]->links.size() > 20);
    CHECK(fx.belts[0]->links.size() == fx.belts[1]->links.size());
    const float still = fx.belts[0]->travel;
    drawn.seconds(1.0f);
    CHECK(fx.belts[0]->travel == doctest::Approx(still));
    drawn.car().throttle = 1.0f;
    drawn.seconds(3.0f);
    // travel is how far round one link the belt is: it moves on by speed x dt each step, within one link's length.
    const float speed = drawn.car().speed, pitch = 0.2f;
    REQUIRE(speed > 0.5f);
    const float before = fx.belts[0]->travel;
    drawn.e.step(1);
    const float moved = std::fmod(fx.belts[0]->travel - before + pitch, pitch);
    CHECK(moved == doctest::Approx(speed / 60.0f).epsilon(0.35));
    CHECK(save_scene(drawn.world()).at("entities").size() == entities);
    drawn.world().get<Tracks>(drawn.find("tank"))->draw = false;
    drawn.seconds(0.1f);
    CHECK(fx.belts.empty());
}

TEST_CASE("hovercraft: it holds its height over land, over water and across the shore between") {
    // The beach rises at 8 degrees toward -Z out of the water at z = 0.
    Field f({ground_node(8), lake(), craft_node("craft", {0, 0.45f, 30})});
    const float skirt = find_boat_preset("hovercraft")->cushion.at("height").get<float>();
    const auto surface = [](float z) { return std::max(0.0f, -z * std::tan(8.0f * kTurn / 360.0f)); };
    f.seconds(6.0f);
    CHECK(f.cushion().overWater);
    CHECK(f.cushion().inflation == doctest::Approx(1.0f));
    const float overSea = f.pos("craft").y;
    CHECK(overSea > 0.4f * skirt);
    CHECK(overSea < 1.2f * skirt);

    f.car("craft").throttle = 1.0f;
    float lowest = 100.0f, highest = -100.0f, tilt = 1.0f;
    for (int i = 0; i < 60 * 40 && f.pos("craft").z > -40.0f; ++i) {
        f.e.step(1);
        const Vec3 p = f.pos("craft");
        const float above = p.y - surface(p.z);
        lowest = std::min(lowest, above);
        highest = std::max(highest, above);
        tilt = std::min(tilt, f.axis({0, 1, 0}, "craft").y);
    }
    MESSAGE("height above the surface ", lowest, " to ", highest, " m, over the sea ", overSea);
    CHECK(f.pos("craft").z <= -40.0f);
    CHECK(lowest > 0.15f * skirt);
    CHECK(highest < 2.0f * skirt);
    CHECK(tilt > 0.95f);
    CHECK_FALSE(f.cushion().overWater);

    f.car("craft").steer = 1.0f;
    CHECK(f.turn(3.0f, "craft") > 0.3f);

    // Without lift it settles on what is under it.
    f.car("craft").throttle = 0.0f;
    f.cushion().lift = 0.0f;
    f.seconds(5.0f);
    CHECK(f.cushion().inflation == 0.0f);
}

TEST_CASE("hovercraft: a box on the deck of a hull thinner than its skirt is not ground") {
    Json craft = craft_node("craft", {0, 1.0f, 0});
    craft["components"]["Collider3D"] = Json::object({{"shape", "box"}, {"size", vec(3, 0.1, 5)}});
    Json cargo = block("cargo", {2.8f, 0.2f, 4.6f}, {0, 1.5f, 0});  // over every point of the cushion
    cargo["components"]["RigidBody3D"] = Json::object({{"type", "dynamic"}, {"mass", 20}});
    Field f(std::vector<Json>{ground_node(), craft, cargo});
    f.seconds(6.0f);
    const float held = f.pos("craft").y;
    f.seconds(4.0f);
    CHECK(held > 0.1f);
    CHECK(held < f.cushion("craft").height + 0.1f);
    CHECK(f.pos("craft").y == doctest::Approx(held).epsilon(0.05));
    CHECK(f.pos("cargo").y > f.pos("craft").y);  // still on the deck
}

TEST_CASE("hovercraft: a convex hull is measured by its model") {
    // The same 3 x 0.6 x 5 m hull twice: a box, and a convex hull of a scaled cube.
    auto rest = [](const Json& collider, Vec3 scale) {
        Json craft = craft_node("craft", {0, 1.0f, 0});
        craft["components"]["Collider3D"] = collider;
        craft["components"]["Transform"]["scale"] = vec(scale.x, scale.y, scale.z);
        craft["children"] = Json::array();
        Field f(std::vector<Json>{ground_node(), craft});
        f.seconds(8.0f);
        return std::array<float, 2>{f.pos("craft").y, f.cushion("craft").gap};
    };
    const auto box =
        rest(Json::object({{"shape", "box"}, {"size", vec(3, 0.6, 5)}, {"offset", vec(0, 0.3, 0)}}), {1, 1, 1});
    const auto hull =
        rest(Json::object({{"shape", "convex"}, {"mesh", "cube"}, {"offset", vec(0, 0.5, 0)}}), {3, 0.6f, 5});
    CHECK(hull[0] == doctest::Approx(box[0]).epsilon(0.05));
    CHECK(hull[1] == doctest::Approx(box[1]).epsilon(0.05));
}

TEST_CASE("hovercraft: stable at a tenth and ten times the mass, and it floats with the cushion off") {
    for (const double ratio : {0.1, 1.0, 10.0}) {
        CAPTURE(ratio);
        Field f({lake(), craft_node("craft", {0, 0.45f, 0}, ratio)});
        f.seconds(8.0f);
        CHECK(f.pos("craft").y > 0.1f);
        CHECK(f.pos("craft").y < 0.6f);
        CHECK(std::fabs(f.body("craft").velocity.y) < 0.05f);
        CHECK(f.axis({0, 1, 0}, "craft").y > 0.999f);
        f.car("craft").throttle = 1.0f;
        f.seconds(5.0f);
        CHECK(f.pos("craft").z < -5.0f);
        CHECK(f.axis({0, 1, 0}, "craft").y > 0.98f);
        f.car("craft").throttle = 0.0f;
        f.cushion().lift = 0.0f;
        f.seconds(15.0f);
        CHECK(f.pos("craft").y < 0.0f);
        CHECK(f.pos("craft").y > -0.5f);
    }
}

TEST_CASE("the tune report drives a tank as a tracked vehicle and says what it cannot drive") {
    Field f({ground_node(), tank_node("tank", "tank"), craft_node("craft", {20, 0.4f, 0})});
    const Json tank = vehicle_tune_report(f.world(), f.find("tank"), Json::object(), VehicleTuneSettings{});
    CAPTURE(tank.dump());
    CHECK(tank["measured"]["topSpeedKmh"].get<double>() > 30.0);
    CHECK(tank["notes"].dump().find("two tracks") != std::string::npos);
    const Json craft = vehicle_tune_report(f.world(), f.find("craft"), Json::object(), VehicleTuneSettings{});
    CAPTURE(craft.dump());
    CHECK_FALSE(craft["ok"].get<bool>());
    CHECK(craft["findings"].dump().find("hovercraft") != std::string::npos);
}
