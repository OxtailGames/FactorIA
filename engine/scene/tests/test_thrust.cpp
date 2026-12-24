// M122: the Propeller and Sail components (fa/scene/thrust.h): the pure formulas with numbers worked out by hand, a scene
// keeps them through a save, and what is wrong between their entities says how to fix it.
#include <doctest.h>

#include <algorithm>
#include <cmath>
#include <limits>
#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/scene/components.h"
#include "fa/scene/serialize.h"
#include "fa/scene/thrust.h"
#include "fa/scene/water.h"

using namespace fa;

namespace {

doctest::Approx near_to(double v) { return doctest::Approx(v).epsilon(0.002); }

const float kNan = std::numeric_limits<float>::quiet_NaN();

bool mentions(const std::vector<VehicleSceneProblem>& problems, const std::string& entity, const std::string& text,
              bool error) {
    return std::any_of(problems.begin(), problems.end(), [&](const VehicleSceneProblem& p) {
        return p.entity == entity && p.error == error && p.message.find(text) != std::string::npos && !p.hint.empty();
    });
}

Entity child(World& world, Entity parent, const std::string& id) {
    const Entity e = world.create(id, id);
    world.set_parent(e, parent);
    return e;
}

}  // namespace

TEST_CASE("thrust: how much of a propeller is under water, and what it gives in each medium") {
    CHECK(thrust_immersion(0.0f, -0.15f, 0.1f) == near_to(1.0));
    CHECK(thrust_immersion(0.0f, 0.0f, 0.2f) == near_to(0.5));
    CHECK(thrust_immersion(0.0f, -0.1f, 0.2f) == near_to(0.75));
    CHECK(thrust_immersion(0.0f, 0.5f, 0.2f) == 0.0f);
    CHECK(thrust_immersion(0.0f, -0.01f, 0.0f) == 1.0f);
    CHECK(thrust_immersion(0.0f, 0.01f, 0.0f) == 0.0f);
    CHECK(thrust_immersion(kNan, 0.0f, 0.2f) == 0.0f);

    CHECK(thrust_medium_share(ThrustMedium::Water, 0.25f) == near_to(0.25));
    CHECK(thrust_medium_share(ThrustMedium::Air, 0.25f) == near_to(0.75));
    CHECK(thrust_medium_share(ThrustMedium::Any, 0.25f) == 1.0f);
    CHECK(thrust_medium_share(ThrustMedium::Water, kNan) == 0.0f);
}

TEST_CASE("thrust: spool, newtons against throttle, reverse and speed, and the direction") {
    CHECK(thrust_spool(0.0f, 1.0f, 0.5f, 0.25f) == near_to(0.5));
    CHECK(thrust_spool(1.0f, -1.0f, 1.0f, 0.5f) == near_to(0.5));
    CHECK(thrust_spool(0.2f, 1.0f, 0.0f, 0.01f) == 1.0f);
    CHECK(thrust_spool(kNan, 1.0f, 1.0f, 0.25f) == near_to(0.25));
    CHECK(thrust_spool(0.0f, 5.0f, 0.0f, 0.01f) == 1.0f);

    CHECK(thrust_newtons(1.0f, 1000.0f, 0.4f, 0.0f, 100.0f) == near_to(1000.0));
    CHECK(thrust_newtons(-1.0f, 1000.0f, 0.4f, 0.0f, 0.0f) == near_to(-400.0));
    CHECK(thrust_newtons(0.5f, 1000.0f, 0.4f, 20.0f, 10.0f) == near_to(250.0));
    CHECK(thrust_newtons(1.0f, 1000.0f, 0.4f, 20.0f, 30.0f) == 0.0f);
    CHECK(thrust_newtons(1.0f, kNan, 0.4f, 0.0f, 0.0f) == 0.0f);

    const Vec3 ahead = thrust_direction(0.0f, 0.0f), right = thrust_direction(0.0f, 90.0f),
               up = thrust_direction(90.0f, 0.0f);
    CHECK(ahead.z == near_to(-1.0));
    CHECK(right.x == near_to(1.0));
    CHECK(up.y == near_to(1.0));
    CHECK(length(thrust_direction(30.0f, 40.0f)) == near_to(1.0));
}

TEST_CASE("thrust: the wash behind a propeller and the force on a rudder") {
    // sqrt(2 T / (rho pi r^2)) standing still.
    CHECK(propeller_wash(1000.0f, 1000.0f, 0.2f, 0.0f) == near_to(3.989));
    CHECK(propeller_wash(1000.0f, 1000.0f, 0.2f, 10.0f) > 0.0f);
    CHECK(propeller_wash(1000.0f, 1000.0f, 0.2f, 10.0f) < propeller_wash(1000.0f, 1000.0f, 0.2f, 0.0f));
    CHECK(propeller_wash(-1000.0f, 1000.0f, 0.2f, 0.0f) == 0.0f);
    CHECK(propeller_wash(1000.0f, 1000.0f, 0.0f, 0.0f) == 0.0f);

    // Turned 30 degrees to the right at 5 m/s ahead: the stern is pushed left (the bow turns right) and held back.
    const Vec2 turned = rudder_force(1000.0f, 0.1f, 30.0f, 5.0f, 0.0f);
    CHECK(turned.x == near_to(-1082.5));
    CHECK(turned.y == near_to(-625.0));
    // Backing, half the force and the other way.
    const Vec2 astern = rudder_force(1000.0f, 0.1f, 30.0f, -5.0f, 0.0f);
    CHECK(astern.x == near_to(541.3));
    CHECK(astern.y == near_to(312.5));
    // Straight, with no drift: nothing. Drifting right, it resists.
    CHECK(length(rudder_force(1000.0f, 0.1f, 0.0f, 5.0f, 0.0f)) == 0.0f);
    CHECK(rudder_force(1000.0f, 0.1f, 0.0f, 5.0f, 1.0f).x < 0.0f);
    CHECK(length(rudder_force(1000.0f, 0.0f, 30.0f, 5.0f, 0.0f)) == 0.0f);
}

TEST_CASE("thrust: a sail by the angle of the wind and the sheet") {
    Sail sail;  // 8 m2, boom to 80 degrees, sheet half way: it stops at 5 + 0.5 * 75 = 42.5
    // A beam wind blowing to the right at 10 m/s.
    const SailForce beam = sail_force(sail, 0.0f, 10.0f, 0.0f);
    CHECK(beam.boomAngle == near_to(42.5));
    CHECK(beam.ahead == near_to(397.0));
    CHECK(beam.aside == near_to(458.0));
    // The mirror wind gives the mirror force.
    const SailForce other = sail_force(sail, 0.0f, -10.0f, 0.0f);
    CHECK(other.boomAngle == near_to(-42.5));
    CHECK(other.ahead == near_to(beam.ahead));
    CHECK(other.aside == near_to(-beam.aside));
    // Head to wind it flaps: nothing.
    const SailForce head = sail_force(sail, -10.0f, 0.0f, 0.0f);
    CHECK(head.ahead == 0.0f);
    CHECK(head.aside == 0.0f);
    // Running before the wind the boom stays on the side it was.
    CHECK(sail_force(sail, 10.0f, 0.0f, 1.0f).boomAngle == near_to(42.5));
    CHECK(sail_force(sail, 10.0f, 0.0f, -1.0f).boomAngle == near_to(-42.5));
    CHECK(sail_force(sail, 10.0f, 0.0f, -1.0f).ahead > 0.0f);
    // autoTrim lets it out to 35 degrees of attack.
    sail.autoTrim = true;
    CHECK(sail_force(sail, 0.0f, 10.0f, 0.0f).boomAngle == near_to(55.0));
    // No wind, no force, and the boom stays.
    const SailForce calm = sail_force(sail, 0.0f, 0.0f, 20.0f);
    CHECK(calm.boomAngle == near_to(20.0));
    CHECK(calm.ahead == 0.0f);
    CHECK(sail_force(sail, kNan, kNan, 0.0f).ahead == 0.0f);
    CHECK(sail_force(sail, kNan, kNan, 0.0f).aside == 0.0f);
}

TEST_CASE("thrust: a scene keeps the fields and the state through a save") {
    World world;
    const Entity body = world.create("boat", "boat");
    world.add<RigidBody3D>(body);
    Propeller p;
    p.medium = ThrustMedium::Air;
    p.control = ThrustControl::Own;
    p.throttle = -0.5f;
    p.maxThrust = 5000.0f;
    p.zeroThrustSpeed = 80.0f;
    p.pitch = 10.0f;
    p.yaw = -20.0f;
    p.steerAngle = 15.0f;
    p.rudderArea = 0.5f;
    p.power = -0.25f;
    p.thrust = -500.0f;
    p.immersion = 0.5f;
    world.add<Propeller>(child(world, body, "fan")) = p;
    Sail s;
    s.area = 12.0f;
    s.autoTrim = true;
    s.boomAngle = -33.0f;
    s.force = 120.0f;
    world.add<Sail>(child(world, body, "sail")) = s;

    const Json saved = save_scene(world);
    World back;
    CHECK(load_scene(back, saved, "boat.scene.json").messages.empty());
    CHECK(save_scene(back).dump() == saved.dump());
    const Propeller* q = back.get<Propeller>(back.find_by_id("fan"));
    REQUIRE(q != nullptr);
    CHECK(q->medium == ThrustMedium::Air);
    CHECK(q->control == ThrustControl::Own);
    CHECK(q->power == p.power);
    CHECK(q->thrust == p.thrust);
    const Sail* t = back.get<Sail>(back.find_by_id("sail"));
    REQUIRE(t != nullptr);
    CHECK(t->boomAngle == s.boomAngle);
    CHECK(t->autoTrim);
}

TEST_CASE("thrust: what is wrong between a propeller, a sail, a boat and their entities") {
    World world;
    const Entity loose = world.create("loose", "loose");
    world.add<Propeller>(loose);
    const Entity rock = world.create("rock", "rock");
    world.add<RigidBody3D>(rock).type = BodyType::Static;
    world.add<Sail>(child(world, rock, "flag"));
    const Entity boat = world.create("boat", "boat");
    world.add<RigidBody3D>(boat);
    world.add<Vehicle>(boat).kind = VehicleKind::Boat;

    std::vector<VehicleSceneProblem> problems;
    thrust_scene_problems(problems, world, false);
    CHECK(mentions(problems, "loose", "no RigidBody3D", true));
    CHECK(mentions(problems, "flag", "not dynamic", true));
    CHECK(mentions(problems, "boat", "no Buoyancy", false));
    CHECK(mentions(problems, "boat", "nothing that pushes it", false));
    CHECK(problems.size() == 4);

    // A prefab of one unit has its body elsewhere.
    problems.clear();
    thrust_scene_problems(problems, world, true);
    CHECK_FALSE(mentions(problems, "loose", "no RigidBody3D", true));

    world.add<Buoyancy>(boat);
    CHECK_FALSE(carries_thrust(world, boat));
    world.add<Propeller>(child(world, child(world, boat, "transom"), "screw"));
    CHECK(carries_thrust(world, boat));
    problems.clear();
    thrust_scene_problems(problems, world, false);
    CHECK_FALSE(mentions(problems, "boat", "no Buoyancy", false));
    CHECK_FALSE(mentions(problems, "boat", "nothing that pushes it", false));

    // A hull with no wheels is a vehicle that reports nothing about them.
    CHECK(vehicle_scene_problems(world, SurfaceTable{}, 1.0f / 60).size() == 2);  // loose and flag

    // A vehicle under another one is its own: its propeller does not push the first.
    World towed;
    const Entity tug = towed.create("tug", "tug");
    const Entity barge = child(towed, tug, "barge");
    towed.add<Vehicle>(barge);
    towed.add<Propeller>(barge);
    CHECK_FALSE(carries_thrust(towed, tug));
}
