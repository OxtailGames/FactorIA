// M122: boats and the thrust components through the whole engine (docs/VEHICLES.md, "Boats"): draught by Archimedes, top
// speed where the thrust equals the drag, no thrust out of the water, rudder and steered units, sails against the wind,
// waves, a current, a capsized hull, and the same state on every run, through a save and a floating-origin rebase.
#include <doctest.h>

#include <algorithm>
#include <cmath>
#include <filesystem>
#include <fstream>
#include <string>
#include <utility>
#include <vector>

#include "fa/core/fs.h"
#include "fa/runtime/engine.h"
#include "fa/runtime/internal/engine_impl.h"
#include "fa/scene/components.h"
#include "fa/scene/serialize.h"
#include "fa/scene/thrust.h"
#include "fa/scene/vehicle.h"
#include "fa/scene/water.h"

using namespace fa;
namespace stdfs = std::filesystem;

namespace {

const char* kBoatProject = R"({
  "format": "factoria.project/1", "name": "Boat Test", "id": "com.example.boat", "mainScene": "scenes/main.scene.json",
  "display": { "width": 320, "height": 180, "scaleMode": "pixelPerfect" }, "physics": { "fixedHz": 60, "pixelsPerMeter": 100 }
})";

Json vec(double x, double y, double z) { return Json::array({x, y, z}); }

// A hull 2 m wide, 1 m high and 4 m long (8 m2 of waterplane) of 2000 kg: in fresh water it rests 0.25 m deep, with the
// entity 0.25 m above the surface.
constexpr float kMass = 2000.0f;
constexpr float kDraught = 0.25f;
constexpr float kRestY = 0.5f - kDraught;

struct Hull {
    std::string id = "boat";
    Vec3 position{0, kRestY, 0};
    Vec3 rotation{};
    Json vehicle = Json::object();                    // Vehicle fields besides kind
    Json buoyancy = Json::object();                   // over angularDrag 4
    Json body = Json::object();                       // over mass, no damping
    std::vector<std::pair<std::string, Json>> units;  // child id -> its components
};

Json unit(const std::string& component, Vec3 at, Json fields = Json::object()) {
    return Json::object({{"Transform", Json::object({{"position", vec(at.x, at.y, at.z)}})}, {component, fields}});
}

// A propeller 0.4 m under the middle of the hull's floor line, well under water at rest.
Json screw(float newtons, Json fields = Json::object()) {
    Json f = Json::object({{"maxThrust", newtons}, {"spoolTime", 0}, {"radius", 0.1}});
    f.update(fields);
    return unit("Propeller", {0, -0.4f, 2}, f);
}

Json hull_node(const Hull& h) {
    Json body = Json::object({{"type", "dynamic"}, {"mass", kMass}, {"linearDamping", 0}, {"angularDamping", 0}});
    body.update(h.body);
    Json buoyancy = Json::object({{"angularDrag", 4}});
    buoyancy.update(h.buoyancy);
    Json vehicle = Json::object({{"kind", "boat"}});
    vehicle.update(h.vehicle);
    Json node = Json::object(
        {{"id", h.id},
         {"components",
          Json::object({{"Transform", Json::object({{"position", vec(h.position.x, h.position.y, h.position.z)},
                                                    {"rotation", vec(h.rotation.x, h.rotation.y, h.rotation.z)}})},
                        {"RigidBody3D", body},
                        {"Collider3D", Json::object({{"shape", "box"}, {"size", vec(2, 1, 4)}})},
                        {"Buoyancy", buoyancy},
                        {"Vehicle", vehicle}})}});
    Json children = Json::array();
    for (const auto& [id, components] : h.units)
        children.push_back(Json::object({{"id", id}, {"components", components}}));
    node["children"] = std::move(children);
    return node;
}

// A lake with its surface at y = 0, without waves unless `fields` says.
Json lake(const Json& fields = Json::object()) {
    Json water = Json::object({{"shape", "plane"}, {"size", Json::array({20000, 20000})}, {"waveHeight", 0}});
    water.update(fields);
    return Json::object(
        {{"id", "lake"}, {"components", Json::object({{"Transform", Json::object()}, {"Water", water}})}});
}

std::string scene_text(const std::vector<Json>& entities, const Json& settings = Json::object()) {
    Json list = Json::array();
    for (const Json& e : entities) list.push_back(e);
    Json s = Json::object({{"gravity3D", vec(0, -9.81, 0)}});
    s.update(settings);
    return Json::object({{"format", "factoria.scene/1"}, {"settings", s}, {"entities", list}}).dump();
}

struct BoatProject {
    stdfs::path dir = fs::make_temp_dir("fa_vehicle_boat").value();
    BoatProject(const std::string& scene, const std::string& project) {
        put("factoria.json", project);
        put("scenes/main.scene.json", scene);
    }
    ~BoatProject() {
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

// A running engine on a scene of `entities`.
struct Sea {
    BoatProject p;
    Engine e;
    explicit Sea(const std::vector<Json>& entities, const Json& settings = Json::object(),
                 const std::string& jobThreads = {}, const std::string& project = kBoatProject)
        : p(scene_text(entities, settings), project) {
        std::string err;
        REQUIRE_MESSAGE(e.init(p.config(jobThreads), nullptr, &err), err);
    }
    ~Sea() { e.shutdown(); }

    World& world() { return e.world(); }
    Entity find(const std::string& id) {
        const Entity x = world().find_by_id(id);
        REQUIRE_MESSAGE(world().alive(x), id);
        return x;
    }
    Vehicle& boat(const std::string& id = "boat") { return *world().get<Vehicle>(find(id)); }
    Propeller& propeller(const std::string& id = "screw") { return *world().get<Propeller>(find(id)); }
    RigidBody3D& body(const std::string& id = "boat") { return *world().get<RigidBody3D>(find(id)); }
    Vec3 pos(const std::string& id = "boat") { return world().world_matrix(find(id)).translation(); }
    Vec3 axis(Vec3 local, const std::string& id = "boat") {
        const Mat4 m = world().world_matrix(find(id));
        return normalize(m.transform_point(local) - m.transform_point({0, 0, 0}));
    }
    Vec3 up(const std::string& id = "boat") { return axis({0, 1, 0}, id); }
    // Radians to the right of -Z.
    float heading(const std::string& id = "boat") {
        const Vec3 f = axis({0, 0, -1}, id);
        return std::atan2(f.x, -f.z);
    }
    float ground_speed(const std::string& id = "boat") {
        const Vec3 v = body(id).velocity;
        return std::sqrt(v.x * v.x + v.z * v.z);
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

// The radius of the circle a boat is on: its speed over how fast its heading turns, over the next two seconds.
float turning_radius(Sea& s) {
    constexpr float kPi2 = 6.2831853f;
    float turned = 0.0f, path = 0.0f, last = s.heading();
    for (int i = 0; i < 120; ++i) {
        s.step();
        const float now = s.heading();
        turned += std::remainder(now - last, kPi2);
        path += s.ground_speed() / 60.0f;
        last = now;
    }
    return path / turned;  // positive to the right
}

}  // namespace

TEST_CASE("boat: it rests at the draught of its weight and waterplane, whatever its hull drag") {
    for (const Json& buoyancy : {Json::object(), Json::object({{"hullDrag", vec(6, 2, 0.3)}, {"planingLift", 0.05}})}) {
        CAPTURE(buoyancy.dump());
        Hull h;
        h.position.y = 0.4f;
        h.buoyancy = buoyancy;
        h.buoyancy["linearDrag"] = 4;
        h.units = {{"screw", screw(1000)}};
        Sea s({lake(), hull_node(h)});
        s.seconds(60.0f);
        CHECK(0.5f - s.pos().y == doctest::Approx(kDraught).epsilon(0.02));
        CHECK(s.up().y > 0.9999f);
        CHECK(s.ground_speed() < 0.01f);
        CHECK(s.propeller().thrust == 0.0f);
    }
}

TEST_CASE("boat: the top speed is where the thrust equals the drag, ahead and astern") {
    // Drag along the hull: mass * linearDrag * hullDrag.z * the submerged share (0.25) * speed = 250 N per m/s.
    Hull h;
    h.buoyancy = Json::object({{"hullDrag", vec(1, 1, 0.5)}});
    h.units = {{"screw", screw(1000)}};
    Sea s({lake(), hull_node(h)});
    s.boat().throttle = 1.0f;
    s.seconds(60.0f);
    CHECK(s.boat().speed == doctest::Approx(4.0f).epsilon(0.03));
    CHECK(s.propeller().thrust == doctest::Approx(1000.0f).epsilon(0.001));
    CHECK(s.propeller().immersion == 1.0f);
    CHECK(std::fabs(s.pos().x) < 0.1f);
    CHECK(s.pos().z < -150.0f);
    // The brake pedal is astern, with 0.4 of the thrust.
    s.boat().throttle = 0.0f;
    s.boat().brake = 1.0f;
    s.seconds(60.0f);
    CHECK(s.boat().speed == doctest::Approx(-1.6f).epsilon(0.03));
    // Gear 0: no thrust.
    s.boat().brake = 0.0f;
    s.boat().throttle = 1.0f;
    s.boat().gear = 0;
    s.seconds(1.0f);
    CHECK(s.propeller().thrust == 0.0f);
    const Json info = s.call("vehicle.info", {{"entity", "boat"}});
    REQUIRE(info.contains("why"));
    CHECK(info.at("why").dump().find("gear is 0") != std::string::npos);
    REQUIRE(info.contains("propellers"));
    CHECK(info.at("propellers").size() == 1);
}

TEST_CASE("boat: vehicle.info says why a boat does not move, for the pedal and the propeller that rule") {
    const auto why = [](Sea& s) {
        s.seconds(0.5f);
        const Json info = s.call("vehicle.info", {{"entity", "boat"}});
        return info.at("why").empty() ? std::string() : info.at("why").dump();
    };
    Hull h;
    h.units = {{"screw", unit("Propeller", {0, -0.4f, 2}, Json::object({{"maxThrust", 1000}, {"spoolTime", 0}}))},
               {"rudder", unit("Propeller", {0, 3, 2}, Json::object({{"maxThrust", 0}, {"rudderArea", 0.1}}))}};
    Sea s({lake(), hull_node(h)});
    CHECK(why(s).find("no throttle") != std::string::npos);
    // Astern the brake does nothing; the rudder above the water is not a dry propeller.
    s.boat().gear = -1;
    s.boat().brake = 1.0f;
    CHECK(why(s).find("throttle is 0") != std::string::npos);
    CHECK(why(s).find("in the water") == std::string::npos);
    s.boat().throttle = 1.0f;
    CHECK(why(s).empty());

    // One with its own throttle does not look at the pedals.
    h.units = {{"screw", unit("Propeller", {0, -0.4f, 2},
                              Json::object({{"maxThrust", 1000}, {"spoolTime", 0}, {"control", "own"}}))}};
    Sea own({lake(), hull_node(h)});
    CHECK(why(own).find("Propeller.throttle") != std::string::npos);
    own.propeller().throttle = 0.1f;
    CHECK(why(own).empty());

    // An air propeller works out of the water.
    h.units = {{"fan", unit("Propeller", {0, 2, 2},
                            Json::object({{"maxThrust", 1000}, {"spoolTime", 0}, {"medium", "air"}}))}};
    Sea air({lake(), hull_node(h)});
    air.boat().throttle = 1.0f;
    CHECK(why(air).empty());
}

TEST_CASE("boat: a propeller out of the water pushes nothing, and half out pushes half") {
    Hull h;
    h.units = {{"screw", unit("Propeller", {0, 1.0f, 2}, Json::object({{"maxThrust", 1000}, {"spoolTime", 0}}))}};
    Sea dry({lake(), hull_node(h)});
    dry.boat().throttle = 1.0f;
    dry.seconds(3.0f);
    CHECK(dry.propeller().thrust == 0.0f);
    CHECK(dry.propeller().immersion == 0.0f);
    CHECK(dry.ground_speed() < 0.01f);
    const Json info = dry.call("vehicle.info", {{"entity", "boat"}});
    REQUIRE(info.contains("why"));
    CHECK(info.at("why").dump().find("in the water") != std::string::npos);

    // The disc's centre at the waterline.
    h.units = {{"screw", unit("Propeller", {0, -kRestY, 2},
                              Json::object({{"maxThrust", 100}, {"spoolTime", 0}, {"radius", 0.2}}))}};
    Sea half({lake(), hull_node(h)});
    half.boat().throttle = 1.0f;
    half.seconds(5.0f);
    CHECK(half.propeller().immersion == doctest::Approx(0.5f).epsilon(0.05));
    CHECK(half.propeller().thrust == doctest::Approx(50.0f).epsilon(0.05));
}

TEST_CASE("boat: thrust in air: any body, its own throttle, spool and the speed it stops at") {
    const auto node = [](const std::string& id, float x, const Json& fields) {
        Json p = Json::object(
            {{"medium", "air"}, {"control", "own"}, {"throttle", 1}, {"maxThrust", 100}, {"spoolTime", 0}});
        p.update(fields);
        return Json::object(
            {{"id", id},
             {"components",
              Json::object(
                  {{"Transform", Json::object({{"position", vec(x, 50, 0)}})},
                   {"RigidBody3D",
                    Json::object({{"type", "dynamic"}, {"mass", 10}, {"linearDamping", 0}, {"angularDamping", 0}})},
                   {"Collider3D", Json::object({{"shape", "box"}, {"size", vec(1, 1, 1)}})},
                   {"Propeller", p}})}});
    };
    Sea s({node("plain", 0, Json::object()), node("limited", 10, Json::object({{"zeroThrustSpeed", 20}})),
           node("wet", 20, Json::object({{"medium", "water"}})), node("spool", 30, Json::object({{"spoolTime", 1}})),
           node("sideways", 40, Json::object({{"yaw", 90}, {"medium", "any"}}))},
          Json::object({{"gravity3D", vec(0, 0, 0)}}));
    s.step(30);
    CHECK(s.propeller("spool").power == doctest::Approx(0.5f).epsilon(0.01));
    s.step(30);
    CHECK(s.body("plain").velocity.z == doctest::Approx(-10.0f).epsilon(0.02));
    CHECK(s.body("wet").velocity.z == 0.0f);
    CHECK(s.body("sideways").velocity.x == doctest::Approx(10.0f).epsilon(0.02));
    s.seconds(19.0f);
    CHECK(s.body("limited").velocity.z == doctest::Approx(-20.0f).epsilon(0.01));
}

TEST_CASE("boat: a steered unit turns it right or left on a circle") {
    const auto radius = [](float steer, const Json& fields) {
        Hull h;
        h.units = {{"screw", screw(1500, fields)}};
        h.buoyancy = Json::object({{"hullDrag", vec(4, 1, 0.5)}});
        h.vehicle = Json::object({{"throttle", 1}, {"steer", steer}});
        Sea s({lake(), hull_node(h)});
        s.seconds(2.0f);
        CHECK(s.heading() * steer > 0.05f);  // to the side the wheel says
        s.seconds(38.0f);
        CHECK(s.up().y > 0.99f);
        return turning_radius(s);
    };
    for (const Json& fields :
         {Json::object({{"steerAngle", 20}}), Json::object({{"rudderArea", 0.1}, {"rudderAngle", 30}})}) {
        const float right = radius(1.0f, fields);
        const float left = radius(-1.0f, fields);
        CHECK(right > 2.0f);
        CHECK(right < 120.0f);
        CHECK(left == doctest::Approx(-right).epsilon(0.05));
    }
}

TEST_CASE("boat: a rudder steers while coasting and the other way backing") {
    const auto turned = [](float velocityZ) {
        Hull h;
        h.units = {{"screw", screw(0, Json::object({{"rudderArea", 0.2}}))}};
        h.buoyancy = Json::object({{"hullDrag", vec(4, 1, 0.1)}});
        h.body = Json::object({{"velocity", vec(0, 0, velocityZ)}});
        h.vehicle = Json::object({{"steer", 1}});
        Sea s({lake(), hull_node(h)});
        s.seconds(0.5f);
        return s.heading();
    };
    const float ahead = turned(-6.0f), astern = turned(6.0f);
    CHECK(ahead > 0.02f);
    CHECK(astern < -0.01f);
    CHECK(-astern < ahead);
    CHECK(std::fabs(turned(0.0f)) < 0.001f);
}

TEST_CASE("boat: hull drag holds it on its course and planing lifts its bow at speed") {
    Hull slide;
    slide.buoyancy = Json::object({{"hullDrag", vec(4, 1, 1)}});
    slide.body = Json::object({{"velocity", vec(3, 0, -3)}});
    slide.units = {{"screw", screw(0)}};
    Sea s({lake(), hull_node(slide)});
    s.seconds(2.0f);
    CHECK(std::fabs(s.body().velocity.x) < 0.5f * std::fabs(s.body().velocity.z));

    const auto run = [](float lift) {
        Hull h;
        h.buoyancy = Json::object({{"hullDrag", vec(1, 10, 1)}, {"planingLift", lift}});
        h.units = {{"screw", screw(3000)}};
        h.vehicle = Json::object({{"throttle", 1}});
        Sea sea({lake(), hull_node(h)});
        sea.seconds(30.0f);
        struct Ride {
            float height, bow, speed;
        };
        return Ride{sea.pos().y, sea.axis({0, 0, -1}).y, sea.boat().speed};
    };
    const auto flat = run(0.0f);
    const auto planing = run(0.2f);
    CHECK(planing.height > flat.height + 0.05f);
    CHECK(planing.bow > flat.bow + 0.01f);
    CHECK(planing.bow < 0.2f);
    CHECK(planing.speed > flat.speed);
}

TEST_CASE("boat: waves neither sink it, throw it nor turn it over") {
    Hull h;
    h.units = {{"screw", screw(2000, Json::object({{"steerAngle", 20}}))}};
    h.vehicle = Json::object({{"throttle", 1}, {"steer", 0.3}});
    h.buoyancy = Json::object({{"hullDrag", vec(4, 10, 0.5)}});
    Sea s({lake(Json::object({{"waveHeight", 0.8}, {"waveLength", 12}, {"seed", 3}})), hull_node(h)});
    float low = 10.0f, high = -10.0f, up = 1.0f;
    for (int i = 0; i < 360; ++i) {
        s.step(10);
        low = std::min(low, s.pos().y);
        high = std::max(high, s.pos().y);
        up = std::min(up, s.up().y);
    }
    CHECK(low > -1.0f);
    CHECK(high < 1.8f);
    CHECK(up > 0.7f);
    CHECK(s.ground_speed() > 1.0f);
}

TEST_CASE("boat: it drifts with a current, and a rope to the bottom holds it head to the stream") {
    const Json stream = Json::object({{"flowSpeed", 1.5}, {"waveDirection", 90}});  // towards +Z
    Hull h;
    h.units = {{"screw", screw(1000)}};
    Sea drift({lake(stream), hull_node(h)});
    drift.seconds(40.0f);
    CHECK(drift.body().velocity.z == doctest::Approx(1.5f).epsilon(0.02));

    Json moored = hull_node([] {
        Hull m;
        m.rotation = {0, 60, 0};
        m.units = {{"screw", screw(1000)}};
        return m;
    }());
    moored["components"]["Joint3D"] = Json::object({{"type", "distance"},
                                                    {"anchor", vec(0, 0, -2)},
                                                    {"connectedAnchor", vec(0, kRestY, -6)},
                                                    {"useLimits", true},
                                                    {"lowerLimit", 0},
                                                    {"upperLimit", 4}});
    Sea s({lake(stream), moored});
    s.seconds(90.0f);
    const Vec3 bow = s.world().world_matrix(s.find("boat")).transform_point({0, 0, -2});
    CHECK(length(bow - Vec3{0, kRestY, -6}) == doctest::Approx(4.0f).epsilon(0.05));
    CHECK(s.ground_speed() < 0.1f);
    CHECK(std::fabs(s.heading()) < 0.2f);
    CHECK(s.up().y > 0.99f);
}

TEST_CASE("boat: capsized, it comes back or stays over by its centre of mass") {
    // The four bottom corners and two points on a deckhouse over the middle: upside down those two have no roll stiffness.
    Json points = Json::array();
    for (const double x : {-1.0, 1.0})
        for (const double z : {-2.0, 2.0}) points.push_back(vec(x, -0.5, z));
    for (const double z : {-1.0, 1.0}) points.push_back(vec(0, 1.5, z));
    const auto after = [&points](float comHeight) {
        Hull h;
        h.rotation = {0, 0, 160};
        h.body = Json::object({{"centerOfMass", vec(0, comHeight, 0)}});
        h.buoyancy = Json::object({{"points", points}, {"hullDrag", vec(2, 10, 2)}});
        h.units = {{"screw", screw(1000)}};
        Sea s({lake(), hull_node(h)});
        s.seconds(60.0f);
        const float settled = s.up().y;
        // Whatever it did by itself, vehicle.set puts a hull back the right way up.
        s.call("vehicle.set", {{"entity", "boat"}, {"upright", true}});
        s.step();
        CHECK(s.up().y > 0.99f);
        return settled;
    };
    CHECK(after(-0.4f) > 0.99f);
    CHECK(after(0.4f) < -0.3f);
}

TEST_CASE("boat: a sail drives it across and before the wind, not into it") {
    const auto sail_for = [](Vec3 wind) {
        Hull h;
        h.buoyancy = Json::object({{"hullDrag", vec(10, 1, 0.3)}});
        h.units = {{"sail", unit("Sail", {0, 2, 0}, Json::object({{"area", 8}, {"autoTrim", true}}))}};
        Sea s({lake(), hull_node(h)}, Json::object({{"wind", vec(wind.x, wind.y, wind.z)}}));
        s.seconds(20.0f);
        CHECK(s.up().y > 0.99f);
        struct Way {
            float ahead, aside, boom, force;
        };
        const Vec3 v = s.body().velocity, f = s.axis({0, 0, -1}), r = s.axis({1, 0, 0});
        const Sail& sail = *s.world().get<Sail>(s.find("sail"));
        return Way{dot(v, f), dot(v, r), sail.boomAngle, sail.force};
    };
    const auto beam = sail_for({8, 0, 0});  // from the left
    CHECK(beam.ahead > 1.0f);
    CHECK(beam.ahead > 2.0f * std::fabs(beam.aside));
    CHECK(beam.aside > 0.0f);
    CHECK(beam.boom > 0.0f);
    CHECK(beam.force > 0.0f);
    const auto downwind = sail_for({0, 0, -8});
    CHECK(downwind.ahead > 1.0f);
    const auto head = sail_for({0, 0, 8});
    CHECK(head.ahead <= 0.0f);
    CHECK(head.ahead > -1.0f);
}

TEST_CASE("boat: the same state hash with 0, 1 and 8 job threads") {
    const auto run = [](const char* threads) {
        std::vector<Json> entities{lake(Json::object({{"waveHeight", 0.5}, {"waveLength", 9}, {"seed", 2}}))};
        for (int i = 0; i < 5; ++i) {
            Hull h;
            h.id = "b" + std::to_string(i);
            h.position = {static_cast<float>(i) * 4.0f, kRestY, static_cast<float>(i) * 2.0f};
            h.vehicle = Json::object({{"throttle", 0.8}, {"steer", (i - 2) * 0.4}});
            h.buoyancy = Json::object({{"hullDrag", vec(4, 2, 0.5)}, {"planingLift", 0.02}});
            h.units = {{h.id + "_screw", screw(3000, Json::object({{"steerAngle", 15}, {"rudderArea", 0.05}}))},
                       {h.id + "_sail", unit("Sail", {0, 2, 0}, Json::object({{"autoTrim", true}}))}};
            entities.push_back(hull_node(h));
        }
        Sea s(entities, Json::object({{"wind", vec(6, 0, 2)}}), threads);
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
    CHECK(run("0") == base);
}

TEST_CASE("boat: a game saved under way goes on from where it was") {
    Hull h;
    h.units = {{"screw", screw(3000, Json::object({{"spoolTime", 2}, {"steerAngle", 15}}))}};
    h.vehicle = Json::object({{"throttle", 1}, {"steer", 0.2}});
    Sea s({lake(), hull_node(h)});
    s.seconds(1.0f);  // half spooled
    const Json saved = save_scene(s.world());
    Sea other({lake()});
    REQUIRE(other.e.load_scene_json_now(saved, "saved").empty());
    CHECK(other.propeller().power == doctest::Approx(0.5f).epsilon(0.02));
    s.seconds(3.0f);
    other.seconds(3.0f);
    CHECK(other.boat().speed == doctest::Approx(s.boat().speed).epsilon(0.02));
    CHECK(length(other.pos() - s.pos()) < 0.3f);
    CHECK(other.propeller().power == doctest::Approx(s.propeller().power));
}

TEST_CASE("boat: sailing through a floating origin rebase changes nothing") {
    const std::string project = R"({
      "format": "factoria.project/1", "name": "Boat Test", "id": "com.example.boat", "mainScene": "scenes/main.scene.json",
      "physics": { "fixedHz": 60 }, "world": { "floatingOrigin": { "enabled": true, "threshold": 100000, "step": 64 } }
    })";
    Hull h;
    h.units = {{"screw", screw(3000)}};
    h.vehicle = Json::object({{"throttle", 1}});
    Sea s({lake(), hull_node(h)}, Json::object(), {}, project);
    s.seconds(20.0f);
    const float speed = s.boat().speed;
    REQUIRE(s.pos().z < -60.0f);
    s.call("world.rebase", {{"entity", "boat"}});
    CHECK(std::fabs(s.pos().z) <= 32.0f);
    s.step(60);
    CHECK(s.boat().speed >= speed);
    CHECK(s.boat().speed == doctest::Approx(speed).epsilon(0.08));
    CHECK(s.pos().y == doctest::Approx(kRestY).epsilon(0.05));
    CHECK(s.propeller().immersion == 1.0f);
}
