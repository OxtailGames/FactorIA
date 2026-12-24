// M122: the AeroSurface, Rotor and Aircraft components (fa/scene/aircraft.h): the pure formulas with numbers worked out
// by hand, and what is wrong between their entities says how to fix it.
#include <doctest.h>

#include <algorithm>
#include <cmath>
#include <limits>
#include <optional>
#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/math.h"
#include "fa/scene/aircraft.h"
#include "fa/scene/components.h"
#include "fa/scene/vehicle.h"

using namespace fa;

namespace {

doctest::Approx near_to(double v) { return doctest::Approx(v).epsilon(0.002); }

bool mentions(const std::vector<VehicleSceneProblem>& problems, const std::string& entity, const std::string& text,
              bool error) {
    return std::any_of(problems.begin(), problems.end(), [&](const VehicleSceneProblem& p) {
        return p.entity == entity && p.error == error && p.message.find(text) != std::string::npos && !p.hint.empty();
    });
}

Entity child(World& world, Entity parent, const std::string& id, Vec3 position) {
    const Entity e = world.create(id, id);
    world.set_parent(e, parent);
    world.add<Transform>(e).position = position;
    return e;
}

}  // namespace

TEST_CASE("aircraft: the air thins with height, and a wing lifts up to its stall") {
    CHECK(air_density(1.225f, 8500.0f, 0.0f) == near_to(1.225));
    CHECK(air_density(1.225f, 8500.0f, 8500.0f) == near_to(1.225 / 2.71828));
    CHECK(air_density(1.225f, 0.0f, 8500.0f) == near_to(1.225));

    AeroSurface s;
    s.area = 16.0f;
    s.chord = 2.0f;
    s.aspectRatio = 0.0f;
    CHECK(surface_aspect(s) == near_to(4.0));
    s.aspectRatio = 7.5f;
    CHECK(surface_aspect(s) == near_to(7.5));
    CHECK(surface_lift_slope(100.0f) < 2.0f * kPi);

    const SurfaceCoefficients flat = surface_coefficients(s, 0.0f, 0.0f);
    const SurfaceCoefficients working = surface_coefficients(s, 10.0f, 0.0f);
    const SurfaceCoefficients below = surface_coefficients(s, -10.0f, 0.0f);
    const SurfaceCoefficients past = surface_coefficients(s, 30.0f, 0.0f);
    CHECK(flat.lift == doctest::Approx(0.0f));
    CHECK(working.lift > 0.5f);
    CHECK(below.lift == near_to(-working.lift));
    CHECK_FALSE(working.stalled);
    CHECK(past.stalled);
    CHECK(past.drag > working.drag);
    CHECK(surface_coefficients(s, 370.0f, 0.0f).lift == near_to(working.lift));  // any angle
    CHECK(surface_coefficients(s, 0.0f, 10.0f).lift > 0.1f);                     // the flap adds lift
}

TEST_CASE("aircraft: flaps add to the most a wing can lift, so it stalls slower") {
    AeroSurface s;
    s.area = 16.0f;
    s.chord = 1.45f;
    s.aspectRatio = 7.5f;
    const auto most = [&](float flap) {
        float lift = 0.0f;
        for (float angle = -20.0f; angle <= 45.0f; angle += 0.25f)
            lift = std::max(lift, surface_coefficients(s, angle, flap).lift);
        return lift;
    };
    const auto stall_speed = [&](float flap) {
        return std::sqrt(2.0f * 1100.0f * 9.81f / (1.225f * s.area * most(flap)));
    };
    CHECK(stall_speed(25.0f) < 0.9f * stall_speed(0.0f));
    CHECK(surface_stall_angle(s, 0.0f) == near_to(15.0));
    CHECK(surface_stall_angle(s, 25.0f) == near_to(21.0));
    CHECK(surface_stall_angle(s, -25.0f) == near_to(15.0));
    // the same upside down
    CHECK(surface_coefficients(s, -8.0f, -25.0f).lift == near_to(-surface_coefficients(s, 8.0f, 25.0f).lift));
}

TEST_CASE("aircraft: a rotor lifts more over the ground and less climbing into its own air") {
    CHECK(rotor_ground_effect(5.0f, 100.0f, 1.0f) == near_to(1.0));
    CHECK(rotor_ground_effect(5.0f, 1.0f, 1.0f) > 1.05f);
    CHECK(rotor_ground_effect(5.0f, 0.0f, 1.0f) <= 1.3f);
    CHECK(rotor_ground_effect(5.0f, 1.0f, 0.0f) == near_to(1.0));
    CHECK(rotor_inflow_share(20.0f, 40.0f) == near_to(0.5));
    CHECK(rotor_inflow_share(-100.0f, 40.0f) == near_to(1.3));
    CHECK(rotor_inflow_share(20.0f, 0.0f) == near_to(1.0));
    CHECK(rotor_inflow_share(std::numeric_limits<float>::quiet_NaN(), 40.0f) == near_to(1.0));
}

TEST_CASE("aircraft: what is wrong in a scene says how to fix it") {
    World world;
    const Entity plane = world.create("plane", "plane");
    world.add<Transform>(plane);
    world.add<RigidBody3D>(plane).type = BodyType::Dynamic;
    world.add<Collider3D>(plane);
    world.add<Vehicle>(plane);
    world.add<Aircraft>(plane);
    std::vector<VehicleSceneProblem> problems;
    aircraft_scene_problems(problems, world, false);
    CHECK(mentions(problems, "plane", "nothing lifts it", false));

    const Entity wing = child(world, plane, "wing", {0, 0, -2});  // ahead of the centre of mass
    world.add<AeroSurface>(wing);
    const std::optional<LiftBalance> balance = aircraft_balance(world, plane);
    REQUIRE(balance);
    CHECK(balance->margin == near_to(-2.0));
    problems.clear();
    aircraft_scene_problems(problems, world, false);
    CHECK(mentions(problems, "plane", "ahead of the centre of mass", false));

    const Entity loose = world.create("loose", "loose");
    world.add<Transform>(loose);
    world.add<Rotor>(loose);
    problems.clear();
    aircraft_scene_problems(problems, world, false);
    CHECK(mentions(problems, "loose", "no RigidBody3D", true));
    problems.clear();
    aircraft_scene_problems(problems, world, true);  // a prefab of one unit
    CHECK_FALSE(mentions(problems, "loose", "no RigidBody3D", true));

    Aircraft a;
    a.inputActions = Json::object({{"pitchUp", 3}, {"pichDown", "down"}, {"player", 9}});
    const std::vector<WorldProblem> wrong = aircraft_problems(a);
    CHECK(wrong.size() == 3);
    for (const WorldProblem& p : wrong) CHECK_FALSE(p.hint.empty());
}
