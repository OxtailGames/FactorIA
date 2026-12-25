// Joint3D: the saved reference (limits that survive a save), ball swing / twist limits, sliders and distance joints.
#include <doctest.h>

#include <chrono>
#include <cmath>
#include <filesystem>
#include <string>
#include <vector>

#include "fa/core/fs.h"
#include "fa/core/jobs.h"
#include "fa/physics/physics.h"
#include "fa/scene/serialize.h"

using namespace fa;

namespace {

constexpr float kDt = 1.0f / 60.0f;

struct Sim {
    World world;
    Physics physics;
    Sim() { physics.init(PhysicsSettings{}); }
    void run(int steps) {
        for (int i = 0; i < steps; ++i) {
            world.events().clear();
            physics.step(world, kDt);
            world.advance_clock(kDt);
            world.flush();
        }
    }
};

Entity add_box(World& w, const char* id, Vec3 pos, Vec3 size, bool dynamic) {
    Entity e = w.create(id, id);
    w.get<Transform>(e)->position = pos;
    w.add<Collider3D>(e).size = size;
    if (dynamic) w.add<RigidBody3D>(e);
    return e;
}

// The scene of `from` written to JSON text and loaded into the fresh `to`.
void save_and_load(const World& from, World& to) {
    const std::string text = save_scene(from).dump();
    auto parsed = parse_json(text, "saved.scene.json");
    REQUIRE(parsed.ok());
    const LoadReport r = load_scene(to, parsed.value(), "saved.scene.json");
    for (const auto& m : r.messages) INFO(m.message);
    REQUIRE(r.ok());
}

// A 1 m rod hinged at its left end to the world, released horizontal: gravity swings it down to the lower limit.
Entity add_rod(World& w, float lower, float upper) {
    Entity e = add_box(w, "rod", {0.5f, 0, 0}, {1.0f, 0.1f, 0.1f}, true);
    Joint3D& j = w.add<Joint3D>(e);
    j.anchor = {-0.5f, 0, 0};
    j.axis = {0, 0, 1};
    j.useLimits = true;
    j.lowerLimit = lower;
    j.upperLimit = upper;
    j.damping = 3.0f;
    return e;
}

// The angle of the rod's +x end about z, degrees, from where it is in the world (the pivot is at the origin).
float rod_angle(const World& w, Entity e) {
    const Vec3 p = w.world_position(e);
    return std::atan2(p.y, p.x) * 180.0f / 3.14159265f;
}

}  // namespace

TEST_CASE("3d joint limits: a hinge saved bent keeps its limits at the same world angle") {
    Sim s;
    Entity rod = add_rod(s.world, -45.0f, 45.0f);
    s.run(180);
    REQUIRE(rod_angle(s.world, rod) == doctest::Approx(-45.0f).epsilon(0.03));
    Sim loaded;
    save_and_load(s.world, loaded.world);
    const Entity again = loaded.world.find_by_id("rod");
    REQUIRE_FALSE(again.is_null());
    loaded.run(180);
    CHECK(rod_angle(loaded.world, again) == doctest::Approx(-45.0f).epsilon(0.03));
    CHECK(loaded.world.get<Joint3D>(again)->angle == doctest::Approx(-45.0f).epsilon(0.03));
}

namespace {

constexpr float kRad = 3.14159265f / 180.0f;

struct TempProjectRoot {
    std::filesystem::path oldRoot = fs::project_root();
    std::filesystem::path dir =
        std::filesystem::temp_directory_path() /
        ("fa_test_joints3d_" + std::to_string(std::chrono::steady_clock::now().time_since_epoch().count()));
    TempProjectRoot() {
        std::filesystem::create_directories(dir);
        fs::set_project_root(dir);
    }
    ~TempProjectRoot() {
        fs::set_project_root(oldRoot);
        std::error_code ec;
        std::filesystem::remove_all(dir, ec);
    }
};

// A static wall at `pos` with a door (1 m wide along +x of the wall) hinged to it about y, turned by a motor.
struct Door {
    Entity wall, door;
};
Door add_door(World& w, float motor) {
    Door d;
    d.wall = add_box(w, "wall", {0, 0, 0}, {0.1f, 1.0f, 0.1f}, false);
    d.door = add_box(w, "door", {0.6f, 0, 0}, {1.0f, 1.0f, 0.1f}, true);
    w.get<RigidBody3D>(d.door)->gravityScale = 0.0f;
    Joint3D& j = w.add<Joint3D>(d.door);
    j.connected = d.wall;
    j.anchor = {-0.6f, 0, 0};
    j.axis = {0, 1, 0};
    j.useLimits = true;
    j.lowerLimit = -60.0f;
    j.upperLimit = 60.0f;
    j.useMotor = true;
    j.motorSpeed = motor;
    j.maxMotorTorque = 100.0f;
    return d;
}

// Degrees between two directions.
float between(Vec3 a, Vec3 b) { return std::acos(clamp(dot(normalize(a), normalize(b)), -1.0f, 1.0f)) / kRad; }

// The local axis `v` of the entity in world space.
Vec3 world_dir(const World& w, Entity e, Vec3 v) {
    return Quat::from_euler_deg(w.get<Transform>(e)->rotation).rotate(v);
}

// A rod hanging from a ball joint at the origin, pointing down -y; gravity off.
Entity add_hanging(World& w, float mass = 1.0f) {
    Entity e = add_box(w, "limb", {0, -0.5f, 0}, {0.1f, 1.0f, 0.1f}, true);
    w.get<RigidBody3D>(e)->gravityScale = 0.0f;
    w.get<RigidBody3D>(e)->mass = mass;
    Joint3D& j = w.add<Joint3D>(e);
    j.type = JointType3D::Ball;
    j.anchor = {0, 0.5f, 0};
    j.axis = {0, -1, 0};
    return e;
}

// Spins the limb about the joint: the angular velocity (deg/s) and the matching linear one.
void kick(World& w, Entity e, Vec3 spin) {
    RigidBody3D* body = w.get<RigidBody3D>(e);
    body->angularVelocity = spin;
    body->velocity = cross(spin * kRad, w.world_position(e));
}

// The largest and the last lean of the limb's axis over `steps`.
float max_lean(Sim& s, Entity e, int steps) {
    float worst = 0.0f;
    for (int i = 0; i < steps; ++i) {
        s.run(1);
        worst = std::max(worst, between(world_dir(s.world, e, {0, -1, 0}), {0, -1, 0}));
    }
    return worst;
}

bool finite(const World& w, Entity e) {
    const Vec3 p = w.world_position(e), r = w.get<Transform>(e)->rotation;
    return std::isfinite(p.x + p.y + p.z + r.x + r.y + r.z);
}

}  // namespace

TEST_CASE("3d joint limits: the reference pose survives a save, a moved origin and a turned copy") {
    Sim s;
    const Door d = add_door(s.world, 90.0f);
    s.run(120);  // against the upper limit
    REQUIRE(s.world.get<Joint3D>(d.door)->angle == doctest::Approx(60.0f).epsilon(0.02));
    CHECK(s.world.get<Joint3D>(d.door)->reference.size() == 18);
    CHECK(s.world.get<Joint3D>(d.door)->referenceBody == d.wall);
    Sim loaded;
    save_and_load(s.world, loaded.world);
    const Entity door = loaded.world.find_by_id("door");
    CHECK(loaded.world.get<Joint3D>(door)->referenceBody == loaded.world.find_by_id("wall"));
    // Both move and turn together, as a placed copy of the pair would: the limits stay with them.
    const Quat turn = Quat::axis_angle_deg({0, 1, 0}, 130.0f);
    for (const Entity e : {door, loaded.world.find_by_id("wall")}) {
        Transform* t = loaded.world.get<Transform>(e);
        t->position = turn.rotate(t->position) + Vec3{100, 0, -50};
        t->rotation = (turn * Quat::from_euler_deg(t->rotation)).to_euler_deg();
    }
    loaded.run(60);
    CHECK(loaded.world.get<Joint3D>(door)->angle == doctest::Approx(60.0f).epsilon(0.02));
    loaded.world.rebase({96, 0, -48});
    loaded.run(30);
    CHECK(loaded.world.get<Joint3D>(door)->angle == doctest::Approx(60.0f).epsilon(0.02));
}

TEST_CASE("3d joint limits: a prefab made from a moved door keeps its limits wherever it is instanced") {
    const TempProjectRoot root;
    Sim s;
    const Door d = add_door(s.world, 90.0f);
    Entity house = s.world.create("house", "house");
    s.world.set_parent(d.wall, house);
    s.world.set_parent(d.door, house);
    s.run(120);
    REQUIRE(fs::write_text("prefabs/house.prefab.json", make_prefab(s.world, house).dump()).ok());
    Sim other;
    LoadReport report;
    const Json overrides = Json::parse(R"({"components":{"Transform":{"position":[20,3,5],"rotation":[0,90,0]}}})");
    const Entity copy = instantiate_prefab(other.world, "prefabs/house.prefab.json", kNullEntity, report, overrides);
    REQUIRE_FALSE(copy.is_null());
    REQUIRE(other.world.children(copy).size() == 2);
    const Entity door = other.world.children(copy)[1];
    CHECK(other.world.get<Joint3D>(door)->referenceBody == other.world.children(copy)[0]);
    other.run(60);
    CHECK(other.world.get<Joint3D>(door)->angle == doctest::Approx(60.0f).epsilon(0.02));
}

TEST_CASE("3d joint limits: a prefab leaves out the reference of a joint to the world, so a turned instance works") {
    const TempProjectRoot root;
    Sim s;
    const Door d = add_door(s.world, 90.0f);
    s.world.get<Joint3D>(d.door)->connected = kNullEntity;
    s.run(10);
    REQUIRE(s.world.get<Joint3D>(d.door)->reference.size() == 18);
    REQUIRE(fs::write_text("prefabs/door.prefab.json", make_prefab(s.world, d.door).dump()).ok());
    Sim other;
    LoadReport report;
    const Json overrides = Json::parse(R"({"components":{"Transform":{"rotation":[0,130,0]}}})");
    const Entity copy = instantiate_prefab(other.world, "prefabs/door.prefab.json", kNullEntity, report, overrides);
    REQUIRE_FALSE(copy.is_null());
    CHECK(other.world.get<Joint3D>(copy)->reference.empty());
    other.world.get<Joint3D>(copy)->useMotor = false;
    other.world.get<RigidBody3D>(copy)->velocity = {};  // the door was saved swinging
    other.world.get<RigidBody3D>(copy)->angularVelocity = {};
    other.run(30);
    CHECK(std::fabs(other.world.get<Joint3D>(copy)->angle) < 1.0f);  // the instance's own pose is its zero
}

TEST_CASE("3d joint limits: editing the axis, the connected body or [] takes the pose again") {
    Sim s;
    const Door d = add_door(s.world, 90.0f);
    s.run(120);
    auto angle = [&]() { return s.world.get<Joint3D>(d.door)->angle; };
    REQUIRE(angle() == doctest::Approx(60.0f).epsilon(0.02));
    s.world.get<Joint3D>(d.door)->useMotor = false;
    s.world.get<Joint3D>(d.door)->axis = {0, 2, 0};  // the same direction, another number: an edit all the same
    s.run(2);
    CHECK(std::fabs(angle()) < 1.0f);
    s.world.get<Joint3D>(d.door)->useMotor = true;
    s.run(120);
    s.world.get<Joint3D>(d.door)->useMotor = false;
    REQUIRE(angle() == doctest::Approx(60.0f).epsilon(0.02));
    s.world.get<Joint3D>(d.door)->reference.clear();
    s.run(2);
    CHECK(std::fabs(angle()) < 1.0f);
    s.world.get<Joint3D>(d.door)->useMotor = true;
    s.run(120);
    s.world.get<Joint3D>(d.door)->connected = kNullEntity;
    s.world.get<Joint3D>(d.door)->useMotor = false;
    s.run(2);
    CHECK(std::fabs(angle()) < 1.0f);
    CHECK(s.world.get<Joint3D>(d.door)->referenceBody.is_null());
}

TEST_CASE("3d joint limits: a hinge past half a turn and a fixed joint load where they were") {
    Sim s;
    const Door d = add_door(s.world, 180.0f);
    s.world.get<Joint3D>(d.door)->lowerLimit = -270.0f;
    s.world.get<Joint3D>(d.door)->upperLimit = 270.0f;
    s.world.get<Joint3D>(d.door)->collideConnected = false;
    s.run(75);
    s.world.get<Joint3D>(d.door)->motorSpeed = 0.0f;
    s.run(5);
    const float saved = s.world.get<Joint3D>(d.door)->angle;
    REQUIRE(saved > 200.0f);
    Sim loaded;
    save_and_load(s.world, loaded.world);
    loaded.run(30);
    CHECK(loaded.world.get<Joint3D>(loaded.world.find_by_id("door"))->angle == doctest::Approx(saved).epsilon(0.01));

    // A welded pair whose bodies were saved a little apart in angle goes back to the welded pose.
    Sim weld;
    Entity base = add_box(weld.world, "base", {0, 0, 0}, {1, 1, 1}, false);
    Entity arm = add_box(weld.world, "arm", {1.5f, 0, 0}, {1.0f, 0.2f, 0.2f}, true);
    Joint3D& j = weld.world.add<Joint3D>(arm);
    j.type = JointType3D::Fixed;
    j.connected = base;
    j.anchor = {-0.5f, 0, 0};
    weld.run(5);
    weld.world.get<Transform>(arm)->rotation = {0, 0, 25};
    Sim again;
    save_and_load(weld.world, again.world);
    again.run(120);
    const Entity welded = again.world.find_by_id("arm");
    CHECK(between(world_dir(again.world, welded, {1, 0, 0}), {1, 0, 0}) < 2.0f);
}

TEST_CASE("3d joint ball: a swinging body never leaves the cone, round or elliptical") {
    for (const float limit : {10.0f, 30.0f, 90.0f, 150.0f, 179.0f}) {
        CAPTURE(limit);
        Sim s;
        Entity limb = add_hanging(s.world);
        s.world.get<Joint3D>(limb)->swingLimit = limit;
        kick(s.world, limb, {200, 0, 170});
        const float worst = max_lean(s, limb, 240);
        CHECK(worst < limit + 1.5f);
        CHECK(worst > std::min(limit, 90.0f) * 0.7f);
        CHECK(finite(s.world, limb));
    }
    // 40 degrees turning about x, 15 about z.
    for (const Vec3 spin : {Vec3{250, 0, 0}, Vec3{0, 0, 250}, Vec3{180, 0, 180}}) {
        CAPTURE(spin);
        Sim s;
        Entity limb = add_hanging(s.world);
        Joint3D* j = s.world.get<Joint3D>(limb);
        j->swingLimit = 40.0f;
        j->swingLimit2 = 15.0f;
        j->swingAxis = {1, 0, 0};
        kick(s.world, limb, spin);
        float worst = 0.0f;  // (lean about x / 40)^2 + (lean about z / 15)^2
        for (int i = 0; i < 240; ++i) {
            s.run(1);
            const Vec3 d = world_dir(s.world, limb, {0, -1, 0});
            const Vec3 c = cross(Vec3{0, -1, 0}, d);
            const float theta = between(d, {0, -1, 0});
            const Vec3 n = length_sq(c) > 1e-10f ? normalize(c) : Vec3{1, 0, 0};
            const float u = theta * n.x / 40.0f, v = theta * n.z / 15.0f;
            worst = std::max(worst, std::sqrt(u * u + v * v));
        }
        CHECK(worst < 1.1f);
        CHECK(worst > 0.8f);
    }
}

TEST_CASE("3d joint ball: 180 is free, and an old ball with useLimits is not limited") {
    Sim s;
    Entity limb = add_hanging(s.world);
    s.world.get<Joint3D>(limb)->useLimits = true;  // lowerLimit / upperLimit mean nothing to a ball
    kick(s.world, limb, {0, 0, 300});
    CHECK(max_lean(s, limb, 120) > 170.0f);
    CHECK(finite(s.world, limb));
}

TEST_CASE("3d joint ball: the twist is clamped, and kept while the body leans") {
    Sim s;
    Entity limb = add_hanging(s.world);
    Joint3D* j = s.world.get<Joint3D>(limb);
    j->twistLowerLimit = -20.0f;
    j->twistUpperLimit = 35.0f;
    auto twist = [&]() {  // the limb's x axis about its own -y, while it hangs straight
        const Vec3 x = world_dir(s.world, limb, {1, 0, 0});
        return std::atan2(x.z, x.x) / kRad;
    };
    float lowest = 0.0f, highest = 0.0f;
    for (const float spin : {400.0f, -400.0f}) {
        s.world.get<RigidBody3D>(limb)->angularVelocity = {0, spin, 0};
        for (int i = 0; i < 90; ++i) {
            s.run(1);
            lowest = std::min(lowest, twist());
            highest = std::max(highest, twist());
        }
    }
    CHECK(lowest == doctest::Approx(-20.0f).epsilon(0.05));
    CHECK(highest == doctest::Approx(35.0f).epsilon(0.05));

    // Swinging inside a cone while spinning: the twist left after the lean is taken out stays in its range.
    j = s.world.get<Joint3D>(limb);
    j->swingLimit = 50.0f;
    kick(s.world, limb, {150, 500, 120});
    float worst = 0.0f;
    for (int i = 0; i < 240; ++i) {
        s.run(1);
        const Quat q = Quat::from_euler_deg(s.world.get<Transform>(limb)->rotation);
        const Vec3 down{0, -1, 0}, d = q.rotate(down);
        const Vec3 c = cross(down, d);
        const Quat swing = Quat::axis_angle_deg(length_sq(c) > 1e-10f ? c : Vec3{1, 0, 0}, between(down, d));
        Quat rest = swing.conjugate() * q;
        if (rest.w < 0.0f) rest = {-rest.x, -rest.y, -rest.z, -rest.w};
        const float t = 2.0f * std::atan2(dot(Vec3{rest.x, rest.y, rest.z}, down), rest.w) / kRad;
        worst = std::max({worst, t - 35.0f, -20.0f - t});
    }
    CHECK(worst < 3.0f);
}

TEST_CASE("3d joint slider: stops at its limits, a motor lifts to them and the position survives a save") {
    Sim s;
    Entity lift = add_box(s.world, "lift", {0, 5, 0}, {1, 0.2f, 1}, true);
    Joint3D& j = s.world.add<Joint3D>(lift);
    j.type = JointType3D::Slider;
    j.axis = {0, 1, 0};
    j.useLimits = true;
    j.lowerLimit = -2.0f;
    j.upperLimit = 1.0f;
    s.world.get<RigidBody3D>(lift)->velocity = {3, 0, 2};  // across the rail: held
    s.run(120);                                            // gravity: down to the lower stop
    CHECK(s.world.get<Joint3D>(lift)->translation == doctest::Approx(-2.0f).epsilon(0.01));
    CHECK(s.world.world_position(lift).y == doctest::Approx(3.0f).epsilon(0.01));
    CHECK(std::fabs(s.world.world_position(lift).x) < 0.02f);
    CHECK(length(s.world.get<Transform>(lift)->rotation) < 1.0f);
    Joint3D* jt = s.world.get<Joint3D>(lift);
    jt->useMotor = true;
    jt->motorSpeed = 1.0f;
    jt->maxMotorTorque = 100.0f;
    s.run(60);
    CHECK(s.world.get<Joint3D>(lift)->translation == doctest::Approx(-1.0f).epsilon(0.05));
    CHECK_FALSE(s.world.get<Joint3D>(lift)->stalled);
    Sim loaded;
    save_and_load(s.world, loaded.world);
    const Entity again = loaded.world.find_by_id("lift");
    loaded.run(1);
    CHECK(loaded.world.get<Joint3D>(again)->translation == doctest::Approx(-1.0f).epsilon(0.05));
    loaded.run(240);
    CHECK(loaded.world.get<Joint3D>(again)->translation == doctest::Approx(1.0f).epsilon(0.01));
    CHECK_FALSE(loaded.world.get<Joint3D>(again)->stalled);
    loaded.world.get<Joint3D>(again)->useLimits = false;
    loaded.world.get<Joint3D>(again)->maxMotorTorque = 2.0f;  // too weak for 1 kg
    loaded.world.get<Joint3D>(again)->useMotor = true;
    loaded.run(5);
    CHECK(loaded.world.get<Joint3D>(again)->translation < 1.0f);
}

TEST_CASE("3d joint distance: a rod holds its length, a rope only its longest") {
    Sim s;
    Entity bob = add_box(s.world, "bob", {2, 0, 0}, {0.2f, 0.2f, 0.2f}, true);
    Joint3D& j = s.world.add<Joint3D>(bob);
    j.type = JointType3D::Distance;
    j.connectedAnchor = {0, 0, 0};
    float shortest = 2.0f, longest = 2.0f;
    for (int i = 0; i < 180; ++i) {
        s.run(1);
        const float len = length(s.world.world_position(bob));
        shortest = std::min(shortest, len);
        longest = std::max(longest, len);
    }
    CHECK(shortest > 1.96f);
    CHECK(longest < 2.04f);
    CHECK(s.world.get<Joint3D>(bob)->translation == doctest::Approx(2.0f).epsilon(0.02));

    Sim rope;
    Entity weight = add_box(rope.world, "weight", {0, -0.5f, 0}, {0.2f, 0.2f, 0.2f}, true);
    Joint3D& r = rope.world.add<Joint3D>(weight);
    r.type = JointType3D::Distance;
    r.useLimits = true;
    r.lowerLimit = 0.0f;
    r.upperLimit = 1.5f;
    rope.run(3);
    CHECK(rope.world.world_position(weight).y < -0.5f);  // slack: it falls
    rope.run(200);
    CHECK(rope.world.world_position(weight).y == doctest::Approx(-1.5f).epsilon(0.02));
}

TEST_CASE("3d joint distance: a spring bounces at springHertz whatever the mass") {
    for (const float mass : {0.5f, 20.0f}) {
        CAPTURE(mass);
        Sim s;
        Entity bob = add_box(s.world, "bob", {2.5f, 0, 0}, {0.2f, 0.2f, 0.2f}, true);
        s.world.get<RigidBody3D>(bob)->gravityScale = 0.0f;
        s.world.get<RigidBody3D>(bob)->mass = mass;
        Joint3D& j = s.world.add<Joint3D>(bob);
        j.type = JointType3D::Distance;
        j.length = 2.0f;
        j.enableSpring = true;
        j.springHertz = 1.0f;
        float previous = 0.5f;
        std::vector<float> crossings;  // times the length passes its rest going down
        for (int i = 1; i <= 240; ++i) {
            s.run(1);
            const float now = s.world.world_position(bob).x - 2.0f;
            if (previous > 0.0f && now <= 0.0f)
                crossings.push_back((static_cast<float>(i - 1) + previous / (previous - now)) * kDt);
            previous = now;
        }
        REQUIRE(crossings.size() >= 3);
        CHECK(crossings[2] - crossings[1] == doctest::Approx(1.0f).epsilon(0.03));
    }
}

TEST_CASE("3d joint: values that cannot work are explained and simulate nothing strange") {
    const auto problem = [](auto&& edit) {
        Sim s;
        Entity e = add_box(s.world, "part", {1, 0, 0}, {1, 1, 1}, true);
        edit(s.world.add<Joint3D>(e));
        s.run(10);
        CHECK(finite(s.world, e));
        const auto all = s.physics.joint_problems3d();
        return all.empty() ? std::string() : all.front();
    };
    CHECK(problem([](Joint3D&) {}).empty());
    CHECK(problem([](Joint3D& j) { j.axis = {0, 0, 0}; }).find("axis") != std::string::npos);
    CHECK(problem([](Joint3D& j) {
              j.type = JointType3D::Slider;
              j.axis = {0, 0, 0};
          }).find("axis") != std::string::npos);
    CHECK(problem([](Joint3D& j) {
              j.useLimits = true;
              j.lowerLimit = 10;
              j.upperLimit = -10;
          }).find("swapped") != std::string::npos);
    CHECK(problem([](Joint3D& j) {
              j.type = JointType3D::Ball;
              j.twistLowerLimit = 10;
              j.twistUpperLimit = -10;
          }).find("twistLowerLimit") != std::string::npos);
    CHECK(problem([](Joint3D& j) {
              j.type = JointType3D::Distance;
              j.useLimits = true;
              j.lowerLimit = -5;
              j.upperLimit = -1;
          }).find("negative") != std::string::npos);
    CHECK(problem([](Joint3D& j) { j.enableSpring = true; }).find("distance") != std::string::npos);
    CHECK(problem([](Joint3D& j) {
              j.type = JointType3D::Distance;
              j.enableSpring = true;
          }).find("springHertz") != std::string::npos);
    CHECK(problem([](Joint3D& j) { j.motorSpeed = std::nanf(""); }).find("finite") != std::string::npos);
    CHECK(problem([](Joint3D& j) { j.swingAxis.x = std::nanf(""); }).find("finite") != std::string::npos);
    CHECK(problem([](Joint3D& j) { j.anchor.y = std::nanf(""); }).find("finite") != std::string::npos);
}

TEST_CASE("3d joint: every type stays finite with mass 1000:1 and at scale 0.01 and 100") {
    for (const JointType3D type :
         {JointType3D::Hinge, JointType3D::Ball, JointType3D::Fixed, JointType3D::Slider, JointType3D::Distance}) {
        for (const float scale : {0.01f, 1.0f, 100.0f}) {
            for (const float mass : {0.001f, 1.0f, 1000.0f}) {
                CAPTURE(static_cast<int>(type));
                CAPTURE(scale);
                CAPTURE(mass);
                Sim s;
                Entity base = add_box(s.world, "base", {0, 0, 0}, {1, 1, 1}, true);
                Entity tip = add_box(s.world, "tip", {2 * scale, 0, 0}, {1, 1, 1}, true);
                s.world.get<Transform>(base)->scale = {scale, scale, scale};
                s.world.get<Transform>(tip)->scale = {scale, scale, scale};
                s.world.get<RigidBody3D>(base)->gravityScale = 0.0f;
                s.world.get<RigidBody3D>(tip)->mass = mass;
                Joint3D& j = s.world.add<Joint3D>(tip);
                j.type = type;
                j.connected = base;
                j.anchor = {-1.0f, 0, 0};
                j.useLimits = true;
                j.lowerLimit = -30.0f;
                j.upperLimit = 30.0f;
                if (type == JointType3D::Slider || type == JointType3D::Distance) {
                    j.lowerLimit = 0.5f * scale;
                    j.upperLimit = 1.5f * scale;
                }
                j.swingLimit = 45.0f;
                j.twistLowerLimit = -45.0f;
                j.twistUpperLimit = 45.0f;
                s.run(120);
                CHECK(finite(s.world, base));
                CHECK(finite(s.world, tip));
                // They stay together (both fall only as far as the heavier one drags them).
                CHECK(length(s.world.world_position(tip) - s.world.world_position(base)) < 5.0f * scale);
            }
        }
    }
}

TEST_CASE("3d joint: the same result with 0, 1 and 8 job threads") {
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
                j.type = static_cast<JointType3D>(i % 5);
                j.connected = previous;
                j.anchor = {-0.25f, 0, 0};
                j.swingLimit = 30.0f;
                j.twistUpperLimit = 30.0f;
                j.useLimits = true;
                if (j.type == JointType3D::Distance) j.upperLimit = 1.0f;
                if (j.type == JointType3D::Slider) j.lowerLimit = -0.1f, j.upperLimit = 0.1f;
                previous = e;
            }
            s.run(120);
            out = save_scene(s.world).dump();
        }
        jobs::stop();
        return out;
    };
    const std::string inline_ = simulate(0);
    CHECK(simulate(1) == inline_);
    CHECK(simulate(8) == inline_);
}

TEST_CASE("3d joint: a number that is not finite in an anchor or axis counts as 0 and the body still sleeps") {
    Sim s;
    Entity e = add_hanging(s.world);
    Joint3D* j = s.world.get<Joint3D>(e);
    j->autoAnchor = false;
    j->connectedAnchor = {std::nanf(""), 0, 0};
    j->swingAxis = {std::nanf(""), 0, 0};
    j->axis = {0, -1, std::nanf("")};
    s.run(120);
    CHECK(finite(s.world, e));
    bool awake = true;
    for (const Json& body : s.physics.debug_state(s.world))
        if (body.value("entity", "") == "limb") awake = body.value("awake", true);
    CHECK_FALSE(awake);  // NaN != NaN must not count as an edit of the joint every step
    for (const float v : s.world.get<Joint3D>(e)->reference) CHECK(std::isfinite(v));
}

TEST_CASE("3d joint limits: a motor or a limit that is switched off lets go") {
    // A level arm held by its motor.
    {
        Sim s;
        Entity rod = add_rod(s.world, -180.0f, 180.0f);
        Joint3D* j = s.world.get<Joint3D>(rod);
        j->useLimits = false;
        j->useMotor = true;
        j->maxMotorTorque = 100.0f;
        s.run(60);
        REQUIRE(std::fabs(rod_angle(s.world, rod)) < 2.0f);
        s.world.get<Joint3D>(rod)->useMotor = false;
        s.run(60);
        CHECK(rod_angle(s.world, rod) < -30.0f);
    }
    // A level arm resting on its lower limit.
    {
        Sim s;
        Entity rod = add_rod(s.world, 0.0f, 45.0f);
        s.run(60);
        REQUIRE(std::fabs(rod_angle(s.world, rod)) < 2.0f);
        s.world.get<Joint3D>(rod)->useLimits = false;
        s.run(60);
        CHECK(rod_angle(s.world, rod) < -30.0f);
    }
    // The same arm on a ball joint (no swing) resting on a twist limit, and then that side is set free.
    {
        Sim s;
        Entity rod = add_rod(s.world, 0.0f, 0.0f);
        Joint3D* j = s.world.get<Joint3D>(rod);
        j->type = JointType3D::Ball;
        j->swingLimit = 0.0f;
        j->twistLowerLimit = 0.0f;
        j->twistUpperLimit = 45.0f;
        s.run(60);
        REQUIRE(std::fabs(rod_angle(s.world, rod)) < 3.0f);
        s.world.get<Joint3D>(rod)->twistLowerLimit = -180.0f;
        s.run(60);
        CHECK(rod_angle(s.world, rod) < -30.0f);
    }
}

TEST_CASE("3d joint ball: turns made with a free twist are not unwound by a limit set later") {
    Sim s;
    Entity limb = add_hanging(s.world);
    s.world.get<Joint3D>(limb)->damping = 0.0f;
    s.world.get<RigidBody3D>(limb)->angularDamping = 0.0f;
    const auto heading = [&] {
        const Vec3 x = world_dir(s.world, limb, {1, 0, 0});
        return std::atan2(x.z, x.x) / kRad;
    };
    float last = heading(), turned = 0.0f;
    const auto run = [&](int steps) {
        for (int i = 0; i < steps; ++i) {
            s.run(1);
            const float now = heading();
            turned += std::remainder(now - last, 360.0f);
            last = now;
        }
    };
    kick(s.world, limb, {0, 360, 0});  // about the joint's own axis: two full turns
    run(120);
    REQUIRE(std::fabs(turned) > 690.0f);
    s.world.get<RigidBody3D>(limb)->angularVelocity = {};
    Joint3D* j = s.world.get<Joint3D>(limb);
    j->twistLowerLimit = -45.0f;
    j->twistUpperLimit = 45.0f;
    turned = 0.0f;
    run(120);
    CHECK(std::fabs(turned) < 5.0f);
}

TEST_CASE("3d joint limits: a prefab instanced twice as big keeps its slider and its rod without a jerk") {
    const TempProjectRoot root;
    Sim s;
    Entity rig = s.world.create("rig", "rig");
    Entity base = add_box(s.world, "base", {0, 0, 0}, {0.2f, 0.2f, 0.2f}, false);
    Entity drawer = add_box(s.world, "drawer", {0, 1, 0}, {0.2f, 0.2f, 0.2f}, true);
    Entity weight = add_box(s.world, "weight", {0, -2, 0}, {0.2f, 0.2f, 0.2f}, true);
    for (const Entity e : {base, drawer, weight}) s.world.set_parent(e, rig);
    s.world.get<RigidBody3D>(drawer)->gravityScale = 0.0f;
    Joint3D& slide = s.world.add<Joint3D>(drawer);
    slide.type = JointType3D::Slider;
    slide.connected = base;
    slide.axis = {1, 0, 0};
    slide.useLimits = true;
    slide.lowerLimit = 0.0f;
    slide.upperLimit = 1.0f;
    slide.useMotor = true;
    slide.motorSpeed = 0.3f;
    slide.maxMotorTorque = 100.0f;
    Joint3D& rod = s.world.add<Joint3D>(weight);
    rod.type = JointType3D::Distance;
    rod.connected = base;
    s.run(60);
    s.world.get<Joint3D>(drawer)->useMotor = false;
    s.world.get<RigidBody3D>(drawer)->velocity = {};
    s.run(2);
    const float slid = s.world.get<Joint3D>(drawer)->translation;
    REQUIRE(slid == doctest::Approx(0.3f).epsilon(0.05));
    REQUIRE(fs::write_text("prefabs/rig.prefab.json", make_prefab(s.world, rig).dump()).ok());

    Sim big;
    LoadReport report;
    const Json overrides = Json::parse(R"({"components":{"Transform":{"scale":[2,2,2]}}})");
    const Entity copy = instantiate_prefab(big.world, "prefabs/rig.prefab.json", kNullEntity, report, overrides);
    REQUIRE_FALSE(copy.is_null());
    REQUIRE(big.world.children(copy).size() == 3);
    const Entity bigDrawer = big.world.children(copy)[1], bigWeight = big.world.children(copy)[2];
    big.world.get<RigidBody3D>(bigDrawer)->velocity = {};
    const Vec3 drawerStart = big.world.world_position(bigDrawer);
    const Vec3 weightStart = big.world.world_position(bigWeight);
    float worst = 0.0f;
    for (int i = 0; i < 60; ++i) {
        big.run(1);
        worst = std::max({worst, length(big.world.world_position(bigDrawer) - drawerStart),
                          length(big.world.world_position(bigWeight) - weightStart)});
    }
    CHECK(worst < 0.02f);
    CHECK(big.world.get<Joint3D>(bigDrawer)->translation == doctest::Approx(2.0f * slid).epsilon(0.02));
    CHECK(big.world.get<Joint3D>(bigWeight)->translation == doctest::Approx(4.0f).epsilon(0.02));
}

TEST_CASE("3d joint frames: a hinge's zero, angle and anchors are the solver's, stepped, loaded and edited") {
    Sim s;
    Entity rod = add_rod(s.world, -45.0f, 45.0f);
    s.physics.sync(s.world);
    auto f = s.physics.joint_frame3d(s.world, rod);
    REQUIRE(f.has_value());
    CHECK(f->problem.empty());
    CHECK(f->angle == doctest::Approx(0.0f));
    CHECK(length(f->anchor) < 1e-4f);
    CHECK(length(f->connectedAnchor) < 1e-4f);
    CHECK(length(f->axis - Vec3{0, 0, 1}) < 1e-4f);
    CHECK(length(f->referenceAxis - Vec3{0, 0, 1}) < 1e-4f);
    CHECK(length(f->zero) == doctest::Approx(1.0f));
    CHECK(std::fabs(dot(f->zero, f->referenceAxis)) < 1e-4f);
    CHECK(f->lower == doctest::Approx(-45.0f));
    CHECK(f->upper == doctest::Approx(45.0f));
    CHECK(s.world.get<Joint3D>(rod)->reference.size() == 0);  // looking takes no reference pose
    const Vec3 zero = f->zero;

    s.run(180);
    f = s.physics.joint_frame3d(s.world, rod);
    REQUIRE(f.has_value());
    CHECK(f->angle == doctest::Approx(rod_angle(s.world, rod)).epsilon(0.03));
    CHECK(f->angle == doctest::Approx(-45.0f).epsilon(0.03));
    CHECK(length(f->zero - zero) < 1e-3f);

    // Loaded bent and only looked at: the saved reference pose, not the present one.
    Sim loaded;
    save_and_load(s.world, loaded.world);
    const Entity again = loaded.world.find_by_id("rod");
    loaded.physics.sync(loaded.world);
    f = loaded.physics.joint_frame3d(loaded.world, again);
    REQUIRE(f.has_value());
    CHECK(f->angle == doctest::Approx(-45.0f).epsilon(0.03));
    CHECK(length(f->zero - zero) < 1e-3f);

    // A limit edited (a drag of its handle) moves neither the reference nor the angle.
    const ArrayF32 reference = loaded.world.get<Joint3D>(again)->reference;
    loaded.world.get<Joint3D>(again)->lowerLimit = -80.0f;
    loaded.physics.sync(loaded.world);
    f = loaded.physics.joint_frame3d(loaded.world, again);
    CHECK(f->lower == doctest::Approx(-80.0f));
    CHECK(f->angle == doctest::Approx(-45.0f).epsilon(0.03));
    CHECK(length(f->zero - zero) < 1e-3f);
    CHECK(loaded.world.get<Joint3D>(again)->reference == reference);

    // Given the wrong way round they are read swapped.
    loaded.world.get<Joint3D>(again)->lowerLimit = 70.0f;
    loaded.physics.sync(loaded.world);
    f = loaded.physics.joint_frame3d(loaded.world, again);
    CHECK(f->lower == doctest::Approx(45.0f));
    CHECK(f->upper == doctest::Approx(70.0f));
    CHECK_FALSE(f->problem.empty());

    CHECK_FALSE(s.physics.joint_frame3d(s.world, s.world.create("plain", "plain")).has_value());
}

TEST_CASE("3d joint frames: a ball's cone, a slider's rail, a distance joint's length and a broken joint") {
    Sim s;
    const Entity ball = add_box(s.world, "ball", {0, -1, 0}, {0.2f, 0.2f, 0.2f}, true);
    Joint3D& b = s.world.add<Joint3D>(ball);
    b.type = JointType3D::Ball;
    b.anchor = {0, 1, 0};
    b.axis = {0, -1, 0};
    b.swingAxis = {1, 0, 0};
    b.swingLimit = 30.0f;
    b.swingLimit2 = 60.0f;
    b.twistLowerLimit = -20.0f;
    const Entity slider = add_box(s.world, "slider", {3, 0, 0}, {0.2f, 0.2f, 0.2f}, true);
    Joint3D& sl = s.world.add<Joint3D>(slider);
    sl.type = JointType3D::Slider;
    sl.axis = {1, 0, 0};
    sl.useLimits = true;
    sl.lowerLimit = -0.5f;
    sl.upperLimit = 1.5f;
    const Entity weight = add_box(s.world, "weight", {6, -2, 0}, {0.2f, 0.2f, 0.2f}, true);
    Joint3D& d = s.world.add<Joint3D>(weight);
    d.type = JointType3D::Distance;
    d.connectedAnchor = {6, 0, 0};
    const Entity bare = s.world.create("bare", "bare");
    s.world.get<Transform>(bare)->position = {12, 0, 0};
    s.world.add<Joint3D>(bare).anchor = {0, 1, 0};
    s.physics.sync(s.world);

    auto f = s.physics.joint_frame3d(s.world, ball);
    REQUIRE(f.has_value());
    CHECK(length(f->anchor) < 1e-4f);
    CHECK(length(f->referenceAxis - Vec3{0, -1, 0}) < 1e-4f);
    CHECK(length(f->swing1 - Vec3{1, 0, 0}) < 1e-4f);
    CHECK(length(f->swing2 - cross(Vec3{0, -1, 0}, Vec3{1, 0, 0})) < 1e-4f);
    CHECK(f->swingLimit1 == doctest::Approx(30.0f));
    CHECK(f->swingLimit2 == doctest::Approx(60.0f));
    CHECK(f->twistLower == doctest::Approx(-20.0f));
    CHECK(f->twistUpper == doctest::Approx(180.0f));

    f = s.physics.joint_frame3d(s.world, slider);
    REQUIRE(f.has_value());
    CHECK(length(f->referenceAxis - Vec3{1, 0, 0}) < 1e-4f);
    CHECK(f->translation == doctest::Approx(0.0f));
    CHECK(f->lower == doctest::Approx(-0.5f));
    CHECK(f->upper == doctest::Approx(1.5f));

    f = s.physics.joint_frame3d(s.world, weight);
    REQUIRE(f.has_value());
    CHECK(length(f->anchor - Vec3{6, -2, 0}) < 1e-4f);
    CHECK(length(f->connectedAnchor - Vec3{6, 0, 0}) < 1e-4f);
    CHECK(f->translation == doctest::Approx(2.0f));
    CHECK(f->length == doctest::Approx(2.0f));

    f = s.physics.joint_frame3d(s.world, bare);
    REQUIRE(f.has_value());
    CHECK(length(f->anchor - Vec3{12, 1, 0}) < 1e-4f);
    CHECK(f->problem.find("RigidBody3D") != std::string::npos);
}

TEST_CASE("3d joints: a hinge, a ball and a fixed joint hold a body of a hundred tonnes") {
    for (JointType3D type : {JointType3D::Hinge, JointType3D::Ball, JointType3D::Fixed}) {
        CAPTURE(static_cast<int>(type));
        Sim s;
        const Entity e = add_box(s.world, "container", {0, -1.5f, 0}, {2, 3, 2}, true);
        s.world.get<RigidBody3D>(e)->mass = 100000.0f;
        Joint3D& j = s.world.add<Joint3D>(e);
        j.type = type;
        j.anchor = {0, 1.5f, 0};
        j.axis = {0, 0, 1};
        s.run(120);
        CHECK(length(s.world.world_position(e) - Vec3{0, -1.5f, 0}) < 0.05f);
    }
}

TEST_CASE("3d joint frames: a sixDof's axes, motions and limits, with those of an edit before a sync") {
    Sim s;
    const Entity box = add_box(s.world, "box", {0, -1, 0}, {0.2f, 0.2f, 0.2f}, true);
    Joint3D& jt = s.world.add<Joint3D>(box);
    jt.type = JointType3D::SixDof;
    jt.linearY = JointMotion3D::Limited;
    jt.linearLower = {0, 0.5f, 0};
    jt.linearUpper = {0, -0.25f, 0};  // the wrong way round: read swapped
    jt.angularZ = JointMotion3D::Limited;
    jt.angularLower = {0, 0, -30};
    jt.angularUpper = {0, 0, 45};
    s.physics.sync(s.world);
    auto f = s.physics.joint_frame3d(s.world, box);
    REQUIRE(f.has_value());
    CHECK(length(f->axes[0] - Vec3{1, 0, 0}) < 1e-4f);
    CHECK(length(f->axes[1] - Vec3{0, 1, 0}) < 1e-4f);
    CHECK(length(f->axes[2] - Vec3{0, 0, 1}) < 1e-4f);
    CHECK(f->motion[0] == JointMotion3D::Locked);
    CHECK(f->motion[1] == JointMotion3D::Limited);
    CHECK(f->motion[5] == JointMotion3D::Limited);
    CHECK(f->dofLower[1] == doctest::Approx(-0.25f));
    CHECK(f->dofUpper[1] == doctest::Approx(0.5f));
    CHECK(f->dofLower[5] == doctest::Approx(-30.0f));
    CHECK(f->dofUpper[5] == doctest::Approx(45.0f));
    CHECK(f->twistAxis == 2);
    CHECK(f->angle == doctest::Approx(0.0f));

    s.world.get<Joint3D>(box)->angularX = JointMotion3D::Free;
    s.world.get<Joint3D>(box)->angularZ = JointMotion3D::Locked;
    f = s.physics.joint_frame3d(s.world, box);
    CHECK(f->motion[3] == JointMotion3D::Free);
    CHECK(f->motion[5] == JointMotion3D::Locked);
    CHECK(f->twistAxis == 0);  // the only rotation left is measured as a turn about X
}
