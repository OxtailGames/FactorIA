// Joint3D: the sixDof type, the orientation motor, breaking and the reactions.
#include <doctest.h>

#include <cmath>
#include <string>
#include <vector>

#include "fa/core/jobs.h"
#include "fa/physics/physics.h"
#include "fa/scene/serialize.h"

using namespace fa;

namespace {

constexpr float kDt = 1.0f / 60.0f;
constexpr float kG = 9.81f;
constexpr float kRad = 3.14159265f / 180.0f;

struct Sim {
    World world;
    Physics physics;
    std::vector<Json> broken;  // the data of every "joint.broken" event, in order
    Sim() { physics.init(PhysicsSettings{}); }
    void run(int steps) {
        for (int i = 0; i < steps; ++i) {
            world.events().clear();
            physics.step(world, kDt);
            for (const GameEvent& e : world.events().game)
                if (e.name == "joint.broken") broken.push_back(e.data);
            world.advance_clock(kDt);
            world.flush();
        }
    }
    bool awake(const std::string& id) const {
        for (const Json& body : physics.debug_state(world))
            if (body.value("entity", std::string()) == id) return body.value("awake", false);
        return false;
    }
};

Entity add_box(World& w, const char* id, Vec3 pos, Vec3 size, bool dynamic) {
    Entity e = w.create(id, id);
    w.get<Transform>(e)->position = pos;
    w.add<Collider3D>(e).size = size;
    if (dynamic) w.add<RigidBody3D>(e);
    return e;
}

void save_and_load(const World& from, World& to) {
    const std::string text = save_scene(from).dump();
    auto parsed = parse_json(text, "saved.scene.json");
    REQUIRE(parsed.ok());
    const LoadReport r = load_scene(to, parsed.value(), "saved.scene.json");
    REQUIRE(r.ok());
}

// A level 1 m rod (1 kg) joined to the world at its left end, which is at the origin.
Entity add_rod(World& w, JointType3D type, float scale = 1.0f) {
    Entity e = add_box(w, "rod", {0.5f * scale, 0, 0}, {scale, 0.1f * scale, 0.1f * scale}, true);
    Joint3D& j = w.add<Joint3D>(e);
    j.type = type;
    j.anchor = {-0.5f * scale, 0, 0};
    return e;
}

// A box of `mass` kg hanging 1 m under its joint with the world.
Entity add_weight(World& w, const char* id, JointType3D type, float mass, float x = 0.0f) {
    Entity e = add_box(w, id, {x, -1.0f, 0}, {0.2f, 0.2f, 0.2f}, true);
    w.get<RigidBody3D>(e)->mass = mass;
    Joint3D& j = w.add<Joint3D>(e);
    j.type = type;
    j.anchor = {0, 1.0f, 0};
    j.axis = {0, 1, 0};  // hinge, slider: along the load
    if (type == JointType3D::Slider) {
        j.useLimits = true;
        j.lowerLimit = 0.0f;
        j.upperLimit = 0.0f;
    }
    return e;
}

// The angle about z of the rod's end, degrees.
float rod_angle(const World& w, Entity e) {
    const Vec3 p = w.world_position(e);
    return std::atan2(p.y, p.x) / kRad;
}

// Degrees turned about z, of a body that only turns about it.
float turned_z(const World& w, Entity e) { return w.get<Transform>(e)->rotation.z; }

constexpr JointType3D kAllTypes[] = {JointType3D::Hinge,  JointType3D::Ball,     JointType3D::Fixed,
                                     JointType3D::Slider, JointType3D::Distance, JointType3D::SixDof};

}  // namespace

TEST_CASE("3d joint sixdof: with everything locked it holds as a fixed joint does") {
    for (const JointType3D type : {JointType3D::Fixed, JointType3D::SixDof}) {
        CAPTURE(static_cast<int>(type));
        Sim s;
        Entity rod = add_rod(s.world, type);
        s.run(180);
        const Vec3 p = s.world.world_position(rod);
        CHECK(std::fabs(p.x - 0.5f) < 0.01f);
        CHECK(std::fabs(p.y) < 0.01f);
        CHECK(std::fabs(p.z) < 0.001f);
        CHECK(std::fabs(turned_z(s.world, rod)) < 0.5f);
        const Joint3D& j = *s.world.get<Joint3D>(rod);
        CHECK(j.reactionForce.y == doctest::Approx(kG).epsilon(0.02));
        CHECK(j.reactionTorque.z == doctest::Approx(0.5f * kG).epsilon(0.02));
    }
}

TEST_CASE("3d joint sixdof: each axis locked, limited or free on its own") {
    SUBCASE("a translation is limited, the others locked") {
        Sim s;
        Entity box = add_box(s.world, "box", {0, 0, 0}, {0.2f, 0.2f, 0.2f}, true);
        Joint3D& j = s.world.add<Joint3D>(box);
        j.type = JointType3D::SixDof;
        j.linearY = JointMotion3D::Limited;
        j.linearLower = {0, -0.5f, 0};
        j.linearUpper = {0, 0, 0};
        s.world.get<RigidBody3D>(box)->velocity = {2.0f, 0, 2.0f};
        s.run(120);
        const Vec3 p = s.world.world_position(box);
        CHECK(p.y == doctest::Approx(-0.5f).epsilon(0.02));
        CHECK(std::fabs(p.x) < 0.01f);
        CHECK(std::fabs(p.z) < 0.01f);
    }
    SUBCASE("the twist is limited") {
        Sim s;
        Entity rod = add_rod(s.world, JointType3D::SixDof);
        Joint3D& j = *s.world.get<Joint3D>(rod);
        j.angularZ = JointMotion3D::Limited;
        j.angularLower = {0, 0, -30};
        j.angularUpper = {0, 0, 30};
        j.damping = 3.0f;
        s.run(240);
        CHECK(rod_angle(s.world, rod) == doctest::Approx(-30.0f).epsilon(0.03));
        CHECK(j.angle == doctest::Approx(-30.0f).epsilon(0.03));
    }
    SUBCASE("a swing about X is limited, one side further than the other") {
        // axis = the rod: Z is along it and X = world -Z, so falling is a positive turn about X.
        Sim s;
        Entity rod = add_rod(s.world, JointType3D::SixDof);
        Joint3D& j = *s.world.get<Joint3D>(rod);
        j.axis = {1, 0, 0};
        j.angularX = JointMotion3D::Limited;
        j.angularLower = {-10, 0, 0};
        j.angularUpper = {25, 0, 0};
        s.run(240);
        CHECK(rod_angle(s.world, rod) == doctest::Approx(-25.0f).epsilon(0.03));
        CHECK(std::fabs(s.world.world_position(rod).z) < 0.01f);
    }
    SUBCASE("a swing about Y is limited") {
        // axis = world up: X stays world X and Y = world -Z, so falling is a positive turn about Y.
        Sim s;
        Entity rod = add_rod(s.world, JointType3D::SixDof);
        Joint3D& j = *s.world.get<Joint3D>(rod);
        j.axis = {0, 1, 0};
        j.angularY = JointMotion3D::Limited;
        j.angularLower = {0, -40, 0};
        j.angularUpper = {0, 15, 0};
        s.run(240);
        CHECK(rod_angle(s.world, rod) == doctest::Approx(-15.0f).epsilon(0.04));
    }
    SUBCASE("a free translation moves, a spring holds it at its rest value") {
        Sim s;
        Entity box = add_box(s.world, "box", {0, 0, 0}, {0.2f, 0.2f, 0.2f}, true);
        Joint3D& j = s.world.add<Joint3D>(box);
        j.type = JointType3D::SixDof;
        j.linearY = JointMotion3D::Free;
        j.linearSpringHertz = {0, 2.0f, 0};
        j.linearSpringRest = {0, 0.3f, 0};
        s.run(240);
        const float omega = 2.0f * 3.14159265f * 2.0f;
        CHECK(s.world.world_position(box).y == doctest::Approx(0.3f - kG / (omega * omega)).epsilon(0.05));
    }
    SUBCASE("an angular spring turns a free axis to its rest value") {
        Sim s;
        Entity box = add_box(s.world, "box", {0, 0, 0}, {0.2f, 0.2f, 0.2f}, true);
        Joint3D& j = s.world.add<Joint3D>(box);
        j.type = JointType3D::SixDof;
        j.angularZ = JointMotion3D::Free;
        j.angularSpringHertz = {0, 0, 2.0f};
        j.angularSpringRest = {0, 0, 40.0f};
        s.run(240);
        CHECK(turned_z(s.world, box) == doctest::Approx(40.0f).epsilon(0.02));
    }
}

TEST_CASE("3d joint sixdof: a motor per axis, with no more than its force") {
    Sim s;
    Entity box = add_box(s.world, "box", {0, 0, 0}, {0.2f, 0.2f, 0.2f}, true);
    Joint3D& j = s.world.add<Joint3D>(box);
    j.type = JointType3D::SixDof;
    SUBCASE("linear: reaches its speed and holds the weight") {
        j.linearY = JointMotion3D::Free;
        j.linearMotorSpeed = {0, 0.5f, 0};
        j.linearMotorForce = {0, 20.0f, 0};
        s.run(120);
        CHECK(s.world.world_position(box).y > 0.85f);  // (gravity pulls during each sub-step before the motor does)
        CHECK(s.world.world_position(box).y < 1.01f);
        CHECK(s.world.get<RigidBody3D>(box)->velocity.y == doctest::Approx(0.5f).epsilon(0.02));
        CHECK(s.world.get<Joint3D>(box)->reactionForce.y == doctest::Approx(kG).epsilon(0.02));
    }
    SUBCASE("linear: too weak for the weight it sinks") {
        j.linearY = JointMotion3D::Free;
        j.linearMotorSpeed = {0, 0.5f, 0};
        j.linearMotorForce = {0, 5.0f, 0};
        s.run(60);
        CHECK(s.world.world_position(box).y < -1.0f);
    }
    SUBCASE("angular, and switched off it lets go") {
        j.angularZ = JointMotion3D::Free;
        j.angularMotorSpeed = {0, 0, 90.0f};
        j.angularMotorTorque = {0, 0, 10.0f};
        s.run(60);
        CHECK(turned_z(s.world, box) == doctest::Approx(90.0f).epsilon(0.02));
        s.world.get<Joint3D>(box)->angularMotorTorque = {};
        s.world.get<RigidBody3D>(box)->angularVelocity = {};
        s.run(30);
        CHECK(turned_z(s.world, box) == doctest::Approx(90.0f).epsilon(0.02));
    }
    SUBCASE("angular: torque 0 is no motor") {
        j.angularZ = JointMotion3D::Free;
        j.angularMotorSpeed = {0, 0, 90.0f};
        s.run(60);
        CHECK(std::fabs(turned_z(s.world, box)) < 0.1f);
    }
}

TEST_CASE("3d joint motor: it turns a ball or sixdof joint to targetRotation") {
    for (const JointType3D type : {JointType3D::Ball, JointType3D::SixDof}) {
        CAPTURE(static_cast<int>(type));
        for (const float ratio : {1.0f, 0.4f}) {
            CAPTURE(ratio);
            Sim s;
            Entity box = add_box(s.world, "box", {0, 0, 0}, {0.4f, 0.2f, 0.2f}, true);
            Joint3D& j = s.world.add<Joint3D>(box);
            j.type = type;
            j.angularX = j.angularY = j.angularZ = JointMotion3D::Free;
            j.targetRotation = {0, 0, 60};
            j.motorHertz = 3.0f;
            j.motorDampingRatio = ratio;
            j.maxMotorTorque = 100.0f;
            float most = 0.0f;
            for (int i = 0; i < 180; ++i) {
                s.run(1);
                most = std::max(most, turned_z(s.world, box));
            }
            CHECK(turned_z(s.world, box) == doctest::Approx(60.0f).epsilon(0.01));
            CHECK(most < (ratio >= 1.0f ? 61.0f : 80.0f));
        }
    }
}

TEST_CASE("3d joint motor: holds a load, and torque 0 or hertz 0 is free") {
    for (const JointType3D type : {JointType3D::Ball, JointType3D::SixDof}) {
        CAPTURE(static_cast<int>(type));
        Sim s;
        Entity rod = add_rod(s.world, type);
        Joint3D& j = *s.world.get<Joint3D>(rod);
        j.angularX = j.angularY = j.angularZ = JointMotion3D::Free;
        j.motorHertz = 10.0f;
        j.maxMotorTorque = 100.0f;
        // Writing the target every step (what drives a ragdoll) neither rebuilds the joint nor lets the load drop.
        s.run(60);
        const ArrayF32 reference = s.world.get<Joint3D>(rod)->reference;
        float lowest = 0.0f, low = 0.0f, high = -90.0f;
        for (int i = 0; i < 120; ++i) {
            s.world.get<Joint3D>(rod)->targetRotation = {0, 0, i % 2 ? 0.001f : 0.0f};
            s.run(1);
            const float a = rod_angle(s.world, rod);
            lowest = std::min(lowest, a);
            if (i >= 60) low = i == 60 ? a : std::min(low, a), high = std::max(high, a);
        }
        CHECK(lowest > -3.0f);
        CHECK(high - low < 0.05f);  // no jitter
        CHECK(s.world.get<Joint3D>(rod)->reference == reference);
        CHECK(s.world.get<Joint3D>(rod)->reactionTorque.z == doctest::Approx(0.5f * kG).epsilon(0.03));

        SUBCASE("less torque than the load needs") {
            s.world.get<Joint3D>(rod)->maxMotorTorque = 3.0f;
            s.run(30);
            CHECK(rod_angle(s.world, rod) < -20.0f);
        }
        SUBCASE("torque 0") {
            s.world.get<Joint3D>(rod)->maxMotorTorque = 0.0f;
            s.run(20);
            CHECK(rod_angle(s.world, rod) < -20.0f);
            CHECK(std::fabs(s.world.get<Joint3D>(rod)->reactionTorque.z) < 0.01f);
        }
        SUBCASE("hertz 0") {
            s.world.get<Joint3D>(rod)->motorHertz = 0.0f;
            s.run(20);
            CHECK(rod_angle(s.world, rod) < -20.0f);
        }
    }
}

TEST_CASE("3d joint motor: stiff on a light body it does not jitter") {
    for (const float hertz : {30.0f, 500.0f}) {
        CAPTURE(hertz);
        Sim s;
        Entity box = add_box(s.world, "box", {0, 0, 0}, {0.05f, 0.05f, 0.05f}, true);
        s.world.get<RigidBody3D>(box)->mass = 0.01f;
        Joint3D& j = s.world.add<Joint3D>(box);
        j.type = JointType3D::Ball;
        j.targetRotation = {20, 30, 40};
        j.motorHertz = hertz;
        j.maxMotorTorque = 1000.0f;
        s.run(60);
        const Vec3 settled = s.world.get<Transform>(box)->rotation;
        for (int i = 0; i < 60; ++i) {
            s.run(1);
            CHECK(length(s.world.get<Transform>(box)->rotation - settled) < 0.1f);
        }
        const Quat want = Quat::from_euler_deg({20, 30, 40});
        const Quat got = Quat::from_euler_deg(s.world.get<Transform>(box)->rotation);
        CHECK(length(got.rotate({1, 0, 0}) - want.rotate({1, 0, 0})) < 0.01f);
        CHECK(length(got.rotate({0, 1, 0}) - want.rotate({0, 1, 0})) < 0.01f);
    }
}

TEST_CASE("3d joint motor: at its target the island sleeps, a new target wakes it") {
    Sim s;
    Entity box = add_box(s.world, "box", {0, 0, 0}, {0.4f, 0.2f, 0.2f}, true);
    Joint3D& j = s.world.add<Joint3D>(box);
    j.type = JointType3D::Ball;
    j.targetRotation = {0, 0, 30};
    j.motorHertz = 4.0f;
    j.maxMotorTorque = 50.0f;
    s.run(240);
    CHECK_FALSE(s.awake("box"));
    CHECK(turned_z(s.world, box) == doctest::Approx(30.0f).epsilon(0.02));
    s.world.get<Joint3D>(box)->targetRotation = {0, 0, -30};
    s.run(1);
    CHECK(s.awake("box"));
    s.run(240);
    CHECK_FALSE(s.awake("box"));
    CHECK(turned_z(s.world, box) == doctest::Approx(-30.0f).epsilon(0.02));
}

TEST_CASE("3d joint break: a hanging mass breaks over its weight and not under it, once") {
    for (const JointType3D type : kAllTypes) {
        CAPTURE(static_cast<int>(type));
        Sim s;
        Entity holds = add_weight(s.world, "holds", type, 10.0f);
        Entity breaks = add_weight(s.world, "breaks", type, 10.0f, 2.0f);
        s.world.get<Joint3D>(holds)->breakForce = 10.0f * kG / 0.9f;
        s.world.get<Joint3D>(breaks)->breakForce = 10.0f * kG * 0.9f;
        s.run(120);
        CHECK_FALSE(s.world.get<Joint3D>(holds)->broken);
        CHECK(s.world.get<Joint3D>(holds)->reactionForce.y == doctest::Approx(10.0f * kG).epsilon(0.02));
        CHECK(s.world.world_position(holds).y == doctest::Approx(-1.0f).epsilon(0.02));
        CHECK(s.world.get<Joint3D>(breaks)->broken);
        CHECK(length(s.world.get<Joint3D>(breaks)->reactionForce) == 0.0f);
        CHECK(s.world.world_position(breaks).y < -5.0f);
        REQUIRE(s.broken.size() == 1);
        CHECK(s.broken[0].value("id", std::string()) == "breaks");
        CHECK(s.broken[0].value("connected", std::string("?")).empty());
        CHECK(s.broken[0].value("force", 0.0) > 10.0 * kG * 0.9);
    }
}

TEST_CASE("3d joint break: by torque, and two in one step are told in the order they were made") {
    Sim s;
    for (const char* id : {"a", "b"}) {
        Entity e = add_box(s.world, id, {0.5f, 0, id[0] == 'a' ? 0.0f : 2.0f}, {1.0f, 0.1f, 0.1f}, true);
        Joint3D& j = s.world.add<Joint3D>(e);
        j.type = JointType3D::Fixed;
        j.anchor = {-0.5f, 0, 0};
        j.breakTorque = 0.5f * kG * 0.9f;
    }
    Entity c = add_box(s.world, "c", {0.5f, 0, 4.0f}, {1.0f, 0.1f, 0.1f}, true);
    Joint3D& j = s.world.add<Joint3D>(c);
    j.type = JointType3D::SixDof;
    j.anchor = {-0.5f, 0, 0};
    j.breakTorque = 0.5f * kG / 0.9f;
    s.run(60);
    CHECK_FALSE(s.world.get<Joint3D>(c)->broken);
    REQUIRE(s.broken.size() == 2);
    CHECK(s.broken[0].value("id", std::string()) == "a");
    CHECK(s.broken[1].value("id", std::string()) == "b");
    CHECK(s.broken[0].value("torque", 0.0) > 0.5 * kG * 0.9);
}

TEST_CASE("3d joint break: saved broken, let go by hand, and joined again") {
    Sim s;
    Entity e = add_weight(s.world, "weight", JointType3D::Ball, 2.0f);
    s.world.get<Joint3D>(e)->breakForce = 5.0f;
    s.run(30);
    REQUIRE(s.broken.size() == 1);

    SUBCASE("a save after breaking keeps it broken") {
        Sim loaded;
        save_and_load(s.world, loaded.world);
        const Entity again = loaded.world.find_by_id("weight");
        const float y = loaded.world.world_position(again).y;
        loaded.run(30);
        CHECK(loaded.world.get<Joint3D>(again)->broken);
        CHECK(loaded.world.world_position(again).y < y - 0.5f);
        CHECK(loaded.broken.empty());
    }
    SUBCASE("broken = false joins them where they are now") {
        const float y = s.world.world_position(e).y;
        s.world.get<Joint3D>(e)->breakForce = 0.0f;
        s.world.get<Joint3D>(e)->broken = false;
        s.run(60);
        CHECK(s.world.world_position(e).y == doctest::Approx(y).epsilon(0.05));
        CHECK(s.world.get<Joint3D>(e)->reactionForce.y == doctest::Approx(2.0f * kG).epsilon(0.02));
        s.world.get<Joint3D>(e)->broken = true;  // by hand: no event
        s.run(30);
        CHECK(s.world.world_position(e).y < y - 0.5f);
        CHECK(s.broken.size() == 1);
    }
}

TEST_CASE("3d joint break: the two bodies collide again") {
    Sim s;
    Entity floor = add_box(s.world, "floor", {0, 0, 0}, {4.0f, 0.2f, 4.0f}, false);
    Entity box = add_box(s.world, "box", {0, 1.0f, 0}, {0.4f, 0.4f, 0.4f}, true);
    Joint3D& j = s.world.add<Joint3D>(box);
    j.type = JointType3D::SixDof;
    j.connected = floor;
    j.linearY = JointMotion3D::Free;
    s.run(90);
    CHECK(s.world.world_position(box).y < -1.0f);  // joined: they pass through each other
    s.world.get<Joint3D>(box)->broken = true;
    s.world.get<Transform>(box)->position = {0, 1.0f, 0};
    s.world.get<RigidBody3D>(box)->velocity = {};
    s.run(90);
    CHECK(s.world.world_position(box).y == doctest::Approx(0.3f).epsilon(0.05));
}

// Only this way round: a heavy body hanging from a light one sinks away with every joint type (the solver's iterations).
TEST_CASE("3d joint sixdof: a light body driven under one 1000 times heavier") {
    Sim s;
    Entity top = add_weight(s.world, "top", JointType3D::SixDof, 1000.0f);
    Entity low = add_box(s.world, "low", {0, -2.0f, 0}, {0.2f, 0.2f, 0.2f}, true);
    Joint3D& j = s.world.add<Joint3D>(low);
    j.type = JointType3D::SixDof;
    j.connected = top;
    j.anchor = {0, 0.5f, 0};
    j.angularZ = JointMotion3D::Free;
    j.targetRotation = {0, 0, 30};
    j.motorHertz = 3.0f;
    j.maxMotorTorque = 1e5f;
    s.run(30);
    CHECK(length(s.world.world_position(top) - Vec3{0, -1.0f, 0}) < 0.01f);
    CHECK(length(s.world.world_position(low) - s.world.world_position(top)) == doctest::Approx(1.0f).epsilon(0.02));
    CHECK(turned_z(s.world, low) > 5.0f);
}

// A locked joint held 1 m from the centre of mass of a small box: solved axis by axis it swung ever harder.
TEST_CASE("3d joint sixdof: locked far from the centre of mass it stays still") {
    Sim s;
    Entity e = add_weight(s.world, "top", JointType3D::SixDof, 1.0f);
    s.world.get<RigidBody3D>(e)->velocity = {0.05f, 0, 0};
    float most = 0.0f;
    for (int i = 0; i < 300; ++i) {
        s.run(1);
        most = std::max(most, length(s.world.get<Transform>(e)->rotation));
    }
    CHECK(most < 0.1f);
    CHECK(length(s.world.world_position(e) - Vec3{0, -1.0f, 0}) < 0.01f);
}

TEST_CASE("3d joint sixdof: scales 0.01 and 100") {
    for (const float scale : {0.01f, 100.0f}) {
        CAPTURE(scale);
        Sim s;
        Entity box = add_box(s.world, "box", {0, 0, 0}, {0.2f * scale, 0.2f * scale, 0.2f * scale}, true);
        Joint3D& j = s.world.add<Joint3D>(box);
        j.type = JointType3D::SixDof;
        j.linearY = JointMotion3D::Limited;
        j.linearLower = {0, -0.5f * scale, 0};
        j.linearUpper = {};
        j.targetRotation = {0, 0, 45};
        j.angularZ = JointMotion3D::Free;
        j.motorHertz = 3.0f;
        j.maxMotorTorque = 1e9f;
        s.run(480);
        CHECK(s.world.world_position(box).y == doctest::Approx(-0.5f * scale).epsilon(0.05));
        CHECK(turned_z(s.world, box) == doctest::Approx(45.0f).epsilon(0.02));
    }
}

TEST_CASE("3d joint sixdof: the same result with 0, 1 and 8 job threads") {
    auto simulate = [](int threads) {
        const jobs::Settings settings = threads == 0 ? jobs::Settings::inline_jobs() : jobs::Settings::threads(threads);
        REQUIRE(jobs::start(settings));
        std::string out;
        {
            Sim s;
            Entity previous = kNullEntity;
            for (int i = 0; i < 8; ++i) {
                const std::string id = "link" + std::to_string(i);
                Entity e = add_box(s.world, id.c_str(), {static_cast<float>(i) * 0.5f, 0, 0}, {0.4f, 0.1f, 0.1f}, true);
                Joint3D& j = s.world.add<Joint3D>(e);
                j.type = i % 3 ? JointType3D::SixDof : JointType3D::Ball;
                j.connected = previous;
                j.anchor = {-0.25f, 0, 0};
                j.linearX = JointMotion3D::Limited;
                j.linearLower = {-0.05f, 0, 0};
                j.linearUpper = {0.05f, 0, 0};
                j.angularY = j.angularZ = JointMotion3D::Limited;
                j.angularSpringHertz = {0, 1.0f, 0};
                j.targetRotation = {0, 0, 10};
                j.motorHertz = 2.0f;
                if (i == 3) j.breakForce = 20.0f;
                previous = e;
            }
            s.run(120);
            out = save_scene(s.world).dump();
            for (const Json& event : s.broken) out += event.dump();
        }
        jobs::stop();
        return out;
    };
    const std::string inline_ = simulate(0);
    CHECK(inline_.find("\"broken\":true") != std::string::npos);
    CHECK(simulate(1) == inline_);
    CHECK(simulate(8) == inline_);
}

// Three or more jointed bodies take the chain path: the anchors' drift is removed by moving the bodies.
TEST_CASE("3d joint sixdof: a chain of them hangs together and sleeps") {
    Sim s;
    Entity previous = kNullEntity;
    std::vector<Entity> links;
    for (int i = 0; i < 4; ++i) {
        const std::string id = "link" + std::to_string(i);
        Entity e = add_box(s.world, id.c_str(), {0.2f + static_cast<float>(i) * 0.4f, 0, 0}, {0.4f, 0.1f, 0.1f}, true);
        Joint3D& j = s.world.add<Joint3D>(e);
        j.type = JointType3D::SixDof;
        j.connected = previous;
        j.anchor = {-0.2f, 0, 0};
        j.angularX = j.angularY = j.angularZ = JointMotion3D::Free;
        previous = e;
        links.push_back(e);
    }
    s.run(900);
    for (std::size_t i = 0; i + 1 < links.size(); ++i)
        CHECK(length(s.world.world_position(links[i + 1]) - s.world.world_position(links[i])) ==
              doctest::Approx(0.4f).epsilon(0.05));
    CHECK(s.world.world_position(links.back()).y < -1.2f);
    CHECK_FALSE(s.awake("link3"));
}

TEST_CASE("3d joint sixdof: no number of a joint or a mass can make a body NaN or infinite") {
    using Set = void (*)(Joint3D&, float);
    const Set sets[] = {
        [](Joint3D& j, float v) { j.anchor = {v, -v, v}; },
        [](Joint3D& j, float v) {
            j.autoAnchor = false;
            j.connectedAnchor = {v, v, -v};
        },
        [](Joint3D& j, float v) { j.axis = {v, v, v}; },
        [](Joint3D& j, float v) { j.swingAxis = {v, -v, v}; },
        [](Joint3D& j, float v) { j.lowerLimit = v; },
        [](Joint3D& j, float v) { j.upperLimit = v; },
        [](Joint3D& j, float v) { j.lowerLimit = j.upperLimit = v; },
        [](Joint3D& j, float v) { j.swingLimit = j.swingLimit2 = v; },
        [](Joint3D& j, float v) { j.twistLowerLimit = j.twistUpperLimit = v; },
        [](Joint3D& j, float v) { j.length = v; },
        [](Joint3D& j, float v) { j.springHertz = v; },
        [](Joint3D& j, float v) {
            j.springHertz = v;
            j.dampingRatio = 0.0f;
        },
        [](Joint3D& j, float v) { j.dampingRatio = v; },
        [](Joint3D& j, float v) { j.motorSpeed = v; },
        [](Joint3D& j, float v) { j.maxMotorTorque = v; },
        [](Joint3D& j, float v) {
            j.motorSpeed = v;
            j.maxMotorTorque = 1e38f;
        },
        [](Joint3D& j, float v) { j.damping = v; },
        [](Joint3D& j, float v) { j.linearLower = j.linearUpper = {v, v, v}; },
        [](Joint3D& j, float v) { j.angularLower = j.angularUpper = {v, v, v}; },
        [](Joint3D& j, float v) {
            j.linearMotorSpeed = j.angularMotorSpeed = {v, v, v};
            j.linearMotorForce = j.angularMotorTorque = {1e38f, 1e38f, 1e38f};
        },
        [](Joint3D& j, float v) { j.linearMotorForce = j.angularMotorTorque = {v, v, v}; },
        [](Joint3D& j, float v) { j.linearSpringHertz = j.angularSpringHertz = {v, v, v}; },
        [](Joint3D& j, float v) {
            j.linearSpringHertz = j.angularSpringHertz = {v, v, v};
            j.linearSpringDamping = j.angularSpringDamping = {0, 0, 0};
        },
        [](Joint3D& j, float v) { j.linearSpringDamping = j.angularSpringDamping = {v, v, v}; },
        [](Joint3D& j, float v) { j.linearSpringRest = j.angularSpringRest = {v, v, v}; },
        [](Joint3D& j, float v) { j.targetRotation = {v, v, v}; },
        [](Joint3D& j, float v) { j.motorHertz = v; },
        [](Joint3D& j, float v) { j.motorDampingRatio = v; },
        [](Joint3D& j, float v) {
            j.motorHertz = v;
            j.motorDampingRatio = 0.0f;
            j.maxMotorTorque = 1e38f;
        },
        [](Joint3D& j, float v) { j.breakForce = j.breakTorque = v; },
    };
    const float values[] = {1e38f, -1e38f, 1e30f, INFINITY, NAN, 1e-45f};
    auto finite = [](Vec3 v) { return std::isfinite(v.x) && std::isfinite(v.y) && std::isfinite(v.z); };
    auto run = [&](JointType3D type, const Set set, float value, float mass) {
        Sim s;
        Entity rod = add_rod(s.world, type);
        Entity tip = add_box(s.world, "tip", {1.2f, 0, 0}, {0.2f, 0.2f, 0.2f}, true);
        s.world.add<Joint3D>(tip).connected = rod;
        s.world.get<RigidBody3D>(tip)->mass = mass;
        for (Entity e : {rod, tip}) {
            Joint3D& j = *s.world.get<Joint3D>(e);
            j.type = type;
            j.useLimits = j.useMotor = j.enableSpring = true;
            j.motorSpeed = 30.0f;
            j.springHertz = 2.0f;
            j.motorHertz = type == JointType3D::Ball || type == JointType3D::SixDof ? 2.0f : 0.0f;
            j.linearX = j.angularY = j.angularZ = JointMotion3D::Limited;
            j.linearY = j.angularX = JointMotion3D::Free;
            j.linearMotorForce = j.angularMotorTorque = {5, 5, 5};
            j.linearMotorSpeed = j.angularMotorSpeed = {1, 1, 1};
            j.linearSpringHertz = j.angularSpringHertz = {1, 1, 1};
            if (set) set(j, value);
        }
        s.run(12);
        bool ok = true;
        for (Entity e : {rod, tip}) {
            const RigidBody3D& rb = *s.world.get<RigidBody3D>(e);
            const Joint3D& j = *s.world.get<Joint3D>(e);
            ok = ok && finite(s.world.world_position(e)) && finite(s.world.get<Transform>(e)->rotation) &&
                 finite(rb.velocity) && finite(rb.angularVelocity) && finite(j.reactionForce) &&
                 finite(j.reactionTorque) && std::isfinite(j.angle) && std::isfinite(j.translation);
        }
        return ok;
    };
    for (const JointType3D type : kAllTypes) {
        CAPTURE(static_cast<int>(type));
        for (const float value : values) {
            CAPTURE(value);
            for (std::size_t i = 0; i < std::size(sets); ++i) {
                CAPTURE(i);
                CHECK(run(type, sets[i], value, 1.0f));
            }
            CHECK(run(type, nullptr, 0.0f, value));
        }
    }
}

namespace {

// A row of 0.2 m bodies, each jointed to the one before it (the first to the world at `anchor`), at the middle of the
// gap between them.
std::vector<Entity> add_links(World& w, const std::vector<Vec3>& at, const std::vector<JointType3D>& types,
                              Vec3 anchor = {}) {
    std::vector<Entity> out;
    for (std::size_t i = 0; i < at.size(); ++i) {
        const std::string id = "link" + std::to_string(i);
        Entity e = add_box(w, id.c_str(), at[i], {0.2f, 0.2f, 0.2f}, true);
        Joint3D& j = w.add<Joint3D>(e);
        j.type = types[i];
        j.anchor = i ? (at[i - 1] - at[i]) * 0.5f : anchor - at[i];
        if (i) j.connected = out.back();
        out.push_back(e);
    }
    return out;
}

// The fastest any of them goes, m/s, over `steps`.
float fastest(Sim& s, const std::vector<Entity>& links, int steps) {
    float top = 0.0f;
    for (int i = 0; i < steps; ++i) {
        s.run(1);
        for (const Entity e : links) {
            const float v = length(s.world.get<RigidBody3D>(e)->velocity);
            REQUIRE(std::isfinite(v));
            top = std::max(top, v);
        }
    }
    return top;
}

}  // namespace

TEST_CASE("3d joint: a heavy body held far from its anchor, with a child, stays where it is") {
    for (const JointType3D type : {JointType3D::Fixed, JointType3D::SixDof, JointType3D::Hinge, JointType3D::Slider}) {
        CAPTURE(static_cast<int>(type));
        Sim s;
        const std::vector<Entity> links =
            add_links(s.world, {{0, -1, 0}, {0, -2, 0}}, {type, JointType3D::Ball}, {0, 1, 0});
        s.world.get<RigidBody3D>(links[0])->mass = 10.0f;
        for (const Entity e : links) s.world.get<Joint3D>(e)->axis = {0, 1, 0};
        Joint3D& top = *s.world.get<Joint3D>(links[0]);
        if (type == JointType3D::Slider) top.useLimits = true, top.lowerLimit = top.upperLimit = 0.0f;
        s.world.get<RigidBody3D>(links[1])->velocity = {1.0f, 0, 0};
        fastest(s, links, 540);
        CHECK(fastest(s, links, 60) < 0.9f);  // the child still swings, no faster than it was pushed
        CHECK(length(s.world.world_position(links[0]) - Vec3{0, -1, 0}) < 0.1f);
    }
}

TEST_CASE("3d joint: a long lever arm settles against limits, motors and locked axes") {
    for (const JointType3D type : {JointType3D::Hinge, JointType3D::Fixed, JointType3D::Slider, JointType3D::SixDof}) {
        for (const int n : {1, 2, 3}) {
            CAPTURE(static_cast<int>(type));
            CAPTURE(n);
            Sim s;
            std::vector<Vec3> at;
            for (int i = 0; i < n; ++i) at.push_back({0.6f * float(i + 1), 0, 0});
            const std::vector<Entity> links = add_links(s.world, at, std::vector<JointType3D>(at.size(), type));
            for (const Entity e : links) {
                Joint3D& j = *s.world.get<Joint3D>(e);
                if (type == JointType3D::Hinge) j.useLimits = true, j.lowerLimit = -1.0f, j.upperLimit = 0.0f;
                if (type == JointType3D::Slider) j.axis = {0, 1, 0}, j.useLimits = true;
                if (type == JointType3D::Slider) j.lowerLimit = j.upperLimit = 0.0f;
            }
            fastest(s, links, 540);
            CHECK(fastest(s, links, 60) < 0.05f);
            CHECK(length(s.world.world_position(links.back()) - at.back()) < 0.12f);
        }
    }
    SUBCASE("a hinge motor turns the arm at its speed") {
        Sim s;
        const std::vector<Entity> links = add_links(s.world, {{0.6f, 0, 0}}, {JointType3D::Hinge});
        Joint3D& j = *s.world.get<Joint3D>(links[0]);
        j.useMotor = true;
        j.motorSpeed = 30.0f;
        j.maxMotorTorque = 100.0f;
        s.run(120);
        for (int i = 0; i < 120; ++i) {
            s.run(1);
            CHECK(std::fabs(s.world.get<RigidBody3D>(links[0])->angularVelocity.z) ==
                  doctest::Approx(30.0f).epsilon(0.02));
        }
    }
}

TEST_CASE("3d joint: 1000 kg hanging from a 1 kg link swings down and never gains speed") {
    for (const JointType3D type : {JointType3D::Ball, JointType3D::Fixed, JointType3D::Hinge, JointType3D::SixDof}) {
        for (const bool level : {false, true}) {
            CAPTURE(static_cast<int>(type));
            CAPTURE(level);
            Sim s;
            const Vec3 a = level ? Vec3{0.6f, 0, 0} : Vec3{0, -1, 0};
            const std::vector<Entity> links = add_links(s.world, {a, a * 2.0f}, {type, type});
            for (const Entity e : links) s.world.get<Joint3D>(e)->axis = {0, 0, 1};
            s.world.get<RigidBody3D>(links[1])->mass = 1000.0f;
            if (!level) s.world.get<RigidBody3D>(links[1])->velocity = {1.0f, 0, 1.0f};
            const float early = fastest(s, links, 120);
            CHECK(early < 6.0f);  // a free fall of the arm's length: 4.9 m/s
            fastest(s, links, 360);
            CHECK(fastest(s, links, 120) < std::max(early, 0.1f));
            CHECK(length(s.world.world_position(links[1])) < 2.0f * length(a) + 0.5f);  // it sags, no more
        }
    }
}

TEST_CASE("3d joint sixdof: turning about one axis goes all the way round, as a hinge does") {
    // The joint's axes are the entity's: X, Y or Z is the only one unlocked.
    for (int axis = 0; axis < 3; ++axis) {
        CAPTURE(axis);
        Sim s;
        Entity box = add_box(s.world, "box", {0, 0, 0}, {0.2f, 0.2f, 0.2f}, true);
        s.world.get<RigidBody3D>(box)->gravityScale = 0.0f;
        Joint3D& j = s.world.add<Joint3D>(box);
        j.type = JointType3D::SixDof;
        JointMotion3D* motion[3] = {&j.angularX, &j.angularY, &j.angularZ};
        *motion[axis] = JointMotion3D::Free;
        Vec3 speed{}, torque{};
        speed[axis] = 180.0f;
        torque[axis] = 10.0f;
        j.angularMotorSpeed = speed;
        j.angularMotorTorque = torque;
        for (int step = 1; step <= 240; ++step) {  // two full turns
            s.run(1);
            const Vec3 w = s.world.get<RigidBody3D>(box)->angularVelocity;
            if (step < 30) continue;
            CAPTURE(step);
            REQUIRE(w[axis] == doctest::Approx(180.0f).epsilon(0.02));
            REQUIRE(std::fabs(w[(axis + 1) % 3]) < 1.0f);
            REQUIRE(std::fabs(w[(axis + 2) % 3]) < 1.0f);
        }
    }
}

TEST_CASE("3d joint motor: a slow soft one is not put to sleep far from its target") {
    Sim s;
    Entity box = add_box(s.world, "box", {0, 0, 0}, {0.2f, 0.2f, 0.2f}, true);
    s.world.get<RigidBody3D>(box)->gravityScale = 0.0f;
    Joint3D& j = s.world.add<Joint3D>(box);
    j.type = JointType3D::Ball;
    j.motorHertz = 0.05f;
    j.motorDampingRatio = 10.0f;  // creeps: under 0.6 degrees a second well before it is there
    j.maxMotorTorque = 100.0f;
    j.targetRotation = {0, 0, 40.0f};
    s.run(600);
    const float at10 = turned_z(s.world, box);
    s.run(600);
    CHECK(turned_z(s.world, box) > at10);
}

TEST_CASE("3d joint break: a scene saved on the way breaks at the same step when loaded") {
    // A rod let go level: the pull at its pivot grows from nothing to 2.5 times its weight at the bottom of the swing.
    for (const JointType3D type : {JointType3D::Ball, JointType3D::Hinge, JointType3D::Distance, JointType3D::SixDof}) {
        CAPTURE(static_cast<int>(type));
        Sim a;
        Entity rod = add_rod(a.world, type);
        Joint3D& j = *a.world.get<Joint3D>(rod);
        j.angularZ = JointMotion3D::Free;
        j.breakForce = 2.0f * kG;
        // The loaded copy does not break in its first 0.2 s (12 steps): the save is early enough for the break to come
        // later than that.
        a.run(8);
        REQUIRE(a.broken.empty());
        Sim b;
        save_and_load(a.world, b.world);
        const Entity copy = b.world.find("rod");
        int ofA = 0, ofB = 0;
        for (int step = 1; step <= 60; ++step) {
            a.run(1);
            b.run(1);
            // Without the correction of the step before, the loaded joint would read some newtons under.
            if (step == 1)
                CHECK(length(b.world.get<Joint3D>(copy)->reactionForce) ==
                      doctest::Approx(length(a.world.get<Joint3D>(rod)->reactionForce)).epsilon(0.02));
            if (!ofA && !a.broken.empty()) ofA = step;
            if (!ofB && !b.broken.empty()) ofB = step;
        }
        REQUIRE(ofA > 0);
        CHECK(ofB == ofA);
    }
}

TEST_CASE("3d joint break: after a real break the two bodies collide again") {
    Sim s;
    Entity table = add_box(s.world, "table", {0, 0, 0}, {2.0f, 0.2f, 2.0f}, true);
    s.world.get<RigidBody3D>(table)->type = BodyType::Static;
    // Joined to the table from inside it: while the joint holds, the two pass through each other.
    Entity box = add_box(s.world, "box", {0, 0.1f, 0}, {0.4f, 0.4f, 0.4f}, true);
    Joint3D& j = s.world.add<Joint3D>(box);
    j.type = JointType3D::Fixed;
    j.connected = table;
    s.run(30);
    CHECK(s.world.world_position(box).y == doctest::Approx(0.1f).epsilon(0.05));
    s.world.get<Joint3D>(box)->breakForce = 0.5f * kG;  // under its own weight
    s.run(120);
    REQUIRE(s.broken.size() == 1);
    CHECK(s.world.get<Joint3D>(box)->broken);
    CHECK(s.world.world_position(box).y == doctest::Approx(0.3f).epsilon(0.05));  // on top of the table, pushed out
}

TEST_CASE("3d joint break: a joint asleep breaks when its breakForce is lowered under what it holds") {
    for (const JointType3D type : kAllTypes) {
        CAPTURE(static_cast<int>(type));
        Sim s;
        Entity box = add_weight(s.world, "w", type, 2.0f);
        s.run(240);
        REQUIRE_FALSE(s.awake("w"));
        s.world.get<Joint3D>(box)->breakForce = 30.0f;  // holds 2 kg: 19.6 N
        s.run(30);
        CHECK(s.broken.empty());
        s.run(240);
        REQUIRE_FALSE(s.awake("w"));
        s.world.get<Joint3D>(box)->breakForce = 10.0f;
        s.run(30);
        CHECK(s.broken.size() == 1);
        s.run(60);
        CHECK(s.world.world_position(box).y < -2.0f);  // falls
    }
}

TEST_CASE("3d joint break: a chain saved at rest just under its breakForce holds when loaded") {
    // Two 1 kg rods welded end to end, sticking out of a wall: the first joint holds both, 19.6 N.
    Sim a;
    // A static floor made before the chain: the chain's bodies are not the first of the world.
    add_box(a.world, "floor", {0, -5.0f, 0}, {10.0f, 1.0f, 10.0f}, false);
    Entity first = add_rod(a.world, JointType3D::Fixed);
    Entity second = add_box(a.world, "tip", {1.5f, 0, 0}, {1.0f, 0.1f, 0.1f}, true);
    Joint3D& j = a.world.add<Joint3D>(second);
    j.type = JointType3D::Fixed;
    j.anchor = {-0.5f, 0, 0};
    j.connected = first;
    a.world.get<Joint3D>(first)->breakForce = 1.1f * 2.0f * kG;
    a.run(60);
    REQUIRE(a.broken.empty());
    Sim b;
    save_and_load(a.world, b.world);
    b.run(30);
    CHECK(b.broken.empty());
}

TEST_CASE("3d joint break: a joint whose anchor is animated breaks like any other") {
    Sim s;
    Entity box = add_weight(s.world, "w", JointType3D::Ball, 1.0f);
    s.world.get<Joint3D>(box)->breakForce = 0.5f * kG;
    for (int step = 1; step <= 30; ++step) {
        // Each edit makes the joint anew from the poses of the bodies; the 0.2 s it was given do not start again.
        s.world.get<Joint3D>(box)->anchor = {0, step % 2 ? 1.0f : 1.0001f, 0};
        s.run(1);
        if (step <= 12) {
            CHECK(s.broken.empty());
            CHECK(s.world.get<Joint3D>(box)->reactionForce.y == doctest::Approx(kG).epsilon(0.05));
        }
    }
    CHECK(s.broken.size() == 1);
}

TEST_CASE("3d joint: a 5 t jib weighs the 1 kg lantern hung from it as 1 kg") {
    Sim s;
    Entity jib = add_box(s.world, "jib", {2.0f, 0, 0}, {4.0f, 0.4f, 0.4f}, true);
    s.world.get<RigidBody3D>(jib)->mass = 5000.0f;
    Joint3D& j = s.world.add<Joint3D>(jib);
    j.type = JointType3D::Fixed;
    j.anchor = {-2.0f, 0, 0};
    Entity lantern = add_box(s.world, "lantern", {4.0f, -1.0f, 0}, {0.2f, 0.2f, 0.2f}, true);
    Joint3D& rope = s.world.add<Joint3D>(lantern);
    rope.type = JointType3D::Ball;
    rope.anchor = {0, 1.0f, 0};
    rope.connected = jib;
    s.run(240);
    CHECK(length(s.world.get<Joint3D>(lantern)->reactionForce) == doctest::Approx(kG).epsilon(0.05));
}

TEST_CASE("3d joint: a boat trailing a light chain weighs what its masses add up to") {
    // The weighbridge is a 500 kg plate held to the world: its reaction is all that rests on it. A box resting on a plate
    // jitters, so the reading is the mean of 10 s.
    Sim s;
    Entity plate = add_box(s.world, "plate", {0, 0, 0}, {4.0f, 0.2f, 4.0f}, true);
    s.world.get<RigidBody3D>(plate)->mass = 500.0f;
    s.world.add<Joint3D>(plate).type = JointType3D::Fixed;
    Entity boat = add_box(s.world, "boat", {0, 0.6f, 0}, {2.0f, 1.0f, 2.0f}, true);
    s.world.get<RigidBody3D>(boat)->mass = 1000.0f;
    Entity last = boat;
    Vec3 at{0, 0.6f, 0};
    for (int i = 0; i < 20; ++i) {  // hangs down the boat's side, clear of the plate
        const Vec3 next{1.05f, 1.0f - 0.04f * static_cast<float>(i), 0};
        const std::string id = "chain" + std::to_string(i);
        Entity link = add_box(s.world, id.c_str(), next, {0.03f, 0.03f, 0.03f}, true);
        s.world.get<RigidBody3D>(link)->mass = 0.1f;
        Joint3D& j = s.world.add<Joint3D>(link);
        j.type = JointType3D::Ball;
        j.anchor = i ? (at - next) * 0.5f : Vec3{-0.02f, 0, 0};
        j.connected = last;
        last = link;
        at = next;
    }
    s.run(120);
    double sum = 0.0;
    for (int i = 0; i < 600; ++i) {
        s.run(1);
        sum += s.world.get<Joint3D>(plate)->reactionForce.y;
    }
    CHECK(sum / 600.0 == doctest::Approx(1502.0 * kG).epsilon(0.02));
}

TEST_CASE("3d joint: an impulse on a link changes its speed by the impulse over its own mass") {
    for (const bool walked : {false, true}) {
        CAPTURE(walked);
        Sim s;
        const std::vector<Entity> links =
            add_links(s.world, {{0, -1, 0}, {0, -2, 0}}, {JointType3D::Ball, JointType3D::Ball});
        for (const Entity e : links) s.world.get<RigidBody3D>(e)->gravityScale = 0.0f;
        s.world.get<RigidBody3D>(links[0])->mass = 0.1f;
        s.world.get<RigidBody3D>(links[1])->mass = 100.0f;
        Entity walker = s.world.create("walker", "walker");
        s.world.get<Transform>(walker)->position = {10.0f, 0, 0};
        s.world.add<CharacterController3D>(walker);
        s.run(10);
        // A character's move brings the bodies up to date before the step does.
        if (walked) REQUIRE(s.physics.move_character(s.world, walker, {0.1f, 0, 0}).has_value());
        s.physics.apply_impulse(s.world, links[0], {0, 0, 0.1f});
        CHECK(s.world.get<RigidBody3D>(links[0])->velocity.z == doctest::Approx(1.0f));
    }
}

TEST_CASE("3d joint: 1000 kg on a 1 kg link gains no energy in 20 s") {
    for (const JointType3D type : {JointType3D::Ball, JointType3D::Fixed, JointType3D::Hinge, JointType3D::SixDof}) {
        CAPTURE(static_cast<int>(type));
        Sim s;
        const std::vector<Entity> links = add_links(s.world, {{0, -1, 0}, {0, -2, 0}}, {type, type});
        for (const Entity e : links) s.world.get<Joint3D>(e)->axis = {0, 0, 1};
        s.world.get<RigidBody3D>(links[1])->mass = 1000.0f;
        s.world.get<RigidBody3D>(links[1])->velocity = {1.0f, 0, 1.0f};
        auto energy = [&]() {  // motion and height, J; the boxes turn with m (0.2^2 + 0.2^2) / 12
            double total = 0.0;
            for (const Entity e : links) {
                const RigidBody3D& rb = *s.world.get<RigidBody3D>(e);
                const double m = rb.mass, v = length(rb.velocity), w = length(rb.angularVelocity) * kRad;
                total += m * (0.5 * v * v + 0.5 * 0.00667 * w * w + 9.81 * s.world.world_position(e).y);
            }
            return total;
        };
        const double start = energy();
        double most = start;
        for (int step = 0; step < 1200; ++step) {
            s.run(1);
            most = std::max(most, energy());
        }
        MESSAGE("gained ", most - start, " J");
        CHECK(most - start < 100.0);  // 1001 kg at 0.45 m/s
    }
}

TEST_CASE("3d joint: a chain thrown past the speed cap is slowed and settles again, whole") {
    Sim s;
    Entity previous = add_box(s.world, "post", {0, 0, 0}, {0.2f, 0.2f, 0.2f}, false);
    for (int i = 0; i < 5; ++i) {
        const std::string id = "link" + std::to_string(i);
        Entity e = add_box(s.world, id.c_str(), {0, -0.5f - float(i), 0}, {0.1f, 0.9f, 0.1f}, true);
        s.world.get<RigidBody3D>(e)->angularDamping = 2.0f;
        s.world.get<RigidBody3D>(e)->linearDamping = 1.0f;
        Joint3D& j = s.world.add<Joint3D>(e);
        j.type = JointType3D::Ball;
        j.connected = previous;
        j.anchor = {0, 0.5f, 0};
        previous = e;
    }
    s.run(10);
    s.world.get<RigidBody3D>(s.world.find("link2"))->velocity = {50000.0f, 0, 0};
    for (int i = 0; i < 1800; ++i) {
        s.run(1);
        for (int k = 0; k < 5; ++k) {
            const Entity e = s.world.find("link" + std::to_string(k));
            REQUIRE(length(s.world.get<RigidBody3D>(e)->velocity) <= 1000.5f);  // false for a NaN too
        }
    }
    for (int k = 0; k < 5; ++k) {
        const Entity e = s.world.find("link" + std::to_string(k));
        CHECK(length(s.world.get<RigidBody3D>(e)->velocity) < 0.5f);
        CHECK(length(s.world.get<Transform>(e)->position - Vec3{0, -0.5f - float(k), 0}) < 0.2f);
    }
}

TEST_CASE("3d joint sixdof: a swing limit of half a degree holds at half a degree") {
    Sim s;
    Entity rod = add_box(s.world, "rod", {0, 0, 0.5f}, {0.1f, 0.1f, 1.0f}, true);
    Joint3D& j = s.world.add<Joint3D>(rod);
    j.type = JointType3D::SixDof;
    j.anchor = {0, 0, -0.5f};
    j.angularX = JointMotion3D::Limited;
    j.angularY = JointMotion3D::Limited;  // two free to turn: X and Y are a swing, not one twist
    j.angularLower = {-0.5f, -0.5f, 0};
    j.angularUpper = {0.5f, 0.5f, 0};
    s.run(120);
    const float sag = std::asin(-s.world.world_position(rod).y / 0.5f) / kRad;
    CHECK(sag > 0.4f);
    CHECK(sag < 0.7f);  // a loaded limit gives about a tenth of a degree
}

TEST_CASE("3d joint: a thin rod welded from the side stays put") {
    // The anchor is 490 and 1000 times the radius of gyration of the rod about its own length away from it.
    for (const float arm : {1.0f, 2.0f}) {
        for (const JointType3D type : {JointType3D::Fixed, JointType3D::SixDof}) {
            CAPTURE(arm);
            CAPTURE(static_cast<int>(type));
            Sim s;
            Entity rod = add_box(s.world, "rod", {0, 0, 0}, {1.0f, 0.005f, 0.005f}, true);
            Joint3D& j = s.world.add<Joint3D>(rod);
            j.type = type;
            j.anchor = {0, 0, -arm};
            s.run(240);
            CHECK(std::fabs(s.world.world_position(rod).y) < 0.02f);
        }
    }
}

TEST_CASE("3d joint sixdof: a swing of exactly half a turn is past its limit, not back at zero") {
    Sim s;
    Entity box = add_box(s.world, "box", {0, 0, 0}, {0.2f, 0.2f, 0.2f}, true);
    s.world.get<RigidBody3D>(box)->gravityScale = 0.0f;
    Joint3D& j = s.world.add<Joint3D>(box);
    j.type = JointType3D::SixDof;
    j.angularX = JointMotion3D::Limited;
    j.angularY = JointMotion3D::Limited;
    j.angularLower = {-30, -30, 0};
    j.angularUpper = {30, 30, 0};
    s.run(2);
    s.world.get<Transform>(box)->rotation = {180.0f, 0, 0};
    s.run(120);
    const Vec3 up = s.world.get<Transform>(box)->rotation;
    CHECK(std::fabs(up.x) < 45.0f);
    CHECK(std::fabs(up.y) < 45.0f);
    CHECK(std::fabs(up.z) < 45.0f);
}
