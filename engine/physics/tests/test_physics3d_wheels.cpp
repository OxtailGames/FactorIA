// Wheels of the 3D solver (fa/physics/wheels.h) against the textbook: compression, bounce, weight shares, braking,
// holding on a slope, rolling over, sleeping, and that nothing hostile breaks it.
#include <doctest.h>

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <cstring>
#include <limits>
#include <string>
#include <vector>

#include "fa/core/hash.h"
#include "fa/core/jobs.h"
#include "fa/physics/physics.h"
#include "fa/physics/wheels.h"
#include "fa/scene/serialize.h"

using namespace fa;

namespace {

constexpr float kDt = 1.0f / 60.0f;
constexpr float kG = 9.81f;
constexpr float kHalfTurn = 3.14159265358979f;
constexpr float kMass = 1000.0f;
constexpr float kRadius = 0.35f;
constexpr float kTravel = 0.2f;
constexpr float kHalfTrack = 0.8f;
constexpr float kHalfBase = 1.3f;
constexpr float kRide = 0.4f;  // the wheels' centres this far under the chassis entity, standing still

struct CarSetup {
    float frequency = 1.5f;
    float damping = 0.35f;
    float mu = 1.0f;
    float mass = kMass;
    Vec3 com{0.0f, 0.0f, 0.0f};
    Vec3 at{0.0f, kRide + kRadius, 0.0f};  // the chassis entity: the wheels stand on y = 0
    Vec3 rotation{0.0f, 0.0f, 0.0f};
    WheelCast cast = WheelCast::Ray;
    std::string name = "car";
};

struct Car {
    Entity chassis;
    std::vector<WheelConstraint> wheels;
};

struct Sim {
    World world;
    Physics physics;
    std::vector<Car> cars;
    std::vector<WheelConstraint> handed;
    Sim() { physics.init(PhysicsSettings{}); }
    void step() {
        world.events().clear();
        handed.clear();
        for (const Car& c : cars) handed.insert(handed.end(), c.wheels.begin(), c.wheels.end());
        physics.set_wheels(handed);
        physics.step(world, kDt);
        for (const WheelState& s : physics.wheel_states())
            for (Car& c : cars)
                for (WheelConstraint& w : c.wheels)
                    if (w.wheel == s.wheel) w.angularSpeed = s.angularSpeed;
        world.advance_clock(kDt);
        world.flush();
    }
    void run(float seconds) {
        for (int i = 0, n = static_cast<int>(seconds / kDt + 0.5f); i < n; ++i) step();
    }
    const WheelState* state(Entity wheel) const {
        for (const WheelState& s : physics.wheel_states())
            if (s.wheel == wheel) return &s;
        return nullptr;
    }
    Vec3 position(Entity e) const { return world.world_position(e); }
    Vec3 velocity(Entity e) { return world.get<RigidBody3D>(e)->velocity; }
    // The entity's axis `local` in the world.
    Vec3 axis(Entity e, Vec3 local) const {
        const Mat4& m = world.world_matrix(e);
        return normalize(m.transform_point(local) - m.transform_point({}));
    }
};

Entity add_box(World& w, const std::string& id, Vec3 pos, Vec3 size, bool dynamic, Vec3 rotation = {}) {
    Entity e = w.create(id, id);
    w.get<Transform>(e)->position = pos;
    w.get<Transform>(e)->rotation = rotation;
    w.add<Collider3D>(e).size = size;
    if (dynamic) w.add<RigidBody3D>(e);
    return e;
}

void add_floor(Sim& s, Vec3 rotation = {}) {
    // The top face passes through the origin whatever the tilt.
    const float tilt = rotation.x * kHalfTurn / 180.0f;
    add_box(s.world, "floor", {0.0f, -std::cos(tilt), -std::sin(tilt)}, {2000.0f, 2.0f, 2000.0f}, false, rotation);
}

TyreCurve flat_tyre(float mu) {
    TyreCurve t;
    t.longitudinal = {{0.1f, mu}, {1.0f, mu}};
    t.lateral = {{8.0f, mu}, {30.0f, mu}};
    t.loadSensitivity = 0.0f;
    return t;
}

// A 1.8 x 0.5 x 4 m chassis on four wheels, front (-Z) left first. Its collider stays clear of the ground.
Car& add_car(Sim& s, const CarSetup& k) {
    Car car;
    car.chassis = add_box(s.world, k.name, k.at, {1.8f, 0.5f, 4.0f}, true, k.rotation);
    RigidBody3D& rb = *s.world.get<RigidBody3D>(car.chassis);
    rb.mass = k.mass;
    rb.centerOfMass = k.com;
    const Suspension spring = suspension_setup(k.frequency, k.damping, k.damping, kTravel, 0.02f, k.mass / 4.0f);
    int i = 0;
    for (const float z : {-kHalfBase, kHalfBase})
        for (const float x : {-kHalfTrack, kHalfTrack}) {
            WheelConstraint w;
            const std::string id = k.name + "_wheel" + std::to_string(i++);
            w.wheel = s.world.create(id, id);
            w.chassis = car.chassis;
            w.anchor = {x, -kRide + kTravel - std::min(spring.sag, kTravel), z};
            w.restLength = kTravel;
            w.radius = kRadius;
            w.cast = k.cast;
            w.suspension = spring;
            w.tyre = flat_tyre(k.mu);
            car.wheels.push_back(w);
        }
    s.cars.push_back(car);
    return s.cars.back();
}

void brake(Car& c, float torque) {
    for (WheelConstraint& w : c.wheels) w.brakeTorque = torque;
}

float total_load(Sim& s, const Car& c) {
    float sum = 0.0f;
    for (const WheelConstraint& w : c.wheels) sum += s.state(w.wheel)->load;
    return sum;
}

}  // namespace

TEST_CASE("wheels: a car at rest compresses its springs by m g / 4 k and each carries a quarter") {
    for (const WheelCast cast : {WheelCast::Ray, WheelCast::Sphere}) {
        Sim s;
        add_floor(s);
        CarSetup k;
        k.cast = cast;
        const Car& c = add_car(s, k);
        for (int i = 0; i < 300; ++i) {  // kept awake: a sleeping vehicle keeps the load of the moment it fell asleep
            s.physics.apply_force(s.world, c.chassis, {});
            s.step();
        }
        const float expected = kMass * kG / (4.0f * c.wheels[0].suspension.stiffness);
        for (const WheelConstraint& w : c.wheels) {
            const WheelState* st = s.state(w.wheel);
            REQUIRE(st);
            CHECK(st->grounded);
            CHECK(st->ground == s.world.find("floor"));
            CHECK(st->normal.y == doctest::Approx(1.0f));
            CHECK(st->compression == doctest::Approx(expected).epsilon(0.01));
            CHECK(st->load == doctest::Approx(kMass * kG / 4.0f).epsilon(0.01));
        }
        CHECK(s.position(c.chassis).y == doctest::Approx(kRide + kRadius).epsilon(0.01));
        MESSAGE("compression expected " << expected << " measured " << s.state(c.wheels[0].wheel)->compression);
    }
}

TEST_CASE("wheels: a car bounces at the suspension's frequency and dies down at its damping ratio") {
    constexpr float kFrequency = 1.5f, kZeta = 0.1f;
    Sim s;
    add_floor(s);
    CarSetup k;
    k.frequency = kFrequency;
    k.damping = kZeta;
    const Car& c = add_car(s, k);
    s.run(10.0f);
    const float rest = s.position(c.chassis).y;
    RigidBody3D* rb = s.world.get<RigidBody3D>(c.chassis);
    rb->velocity = {0.0f, 0.3f, 0.0f};
    std::vector<float> peaks, times;
    float before = 0.0f, last = 0.0f;
    for (int i = 1; i < 240 && peaks.size() < 4; ++i) {
        s.step();
        const float y = s.position(c.chassis).y - rest;
        if (i > 2 && last > before && last >= y &&
            last > 0.0f) {  // a crest, refined by a parabola through three samples
            const float den = before - 2.0f * last + y;
            const float shift = den != 0.0f ? 0.5f * (before - y) / den : 0.0f;
            peaks.push_back(last - 0.25f * (before - y) * shift);
            times.push_back((static_cast<float>(i - 1) + shift) * kDt);
        }
        before = last;
        last = y;
    }
    REQUIRE(peaks.size() >= 3);
    const float damped = kFrequency * std::sqrt(1.0f - kZeta * kZeta);
    const float ratio = std::exp(-2.0f * kHalfTurn * kZeta / std::sqrt(1.0f - kZeta * kZeta));
    const float measured = 1.0f / (times[1] - times[0]);
    MESSAGE("frequency expected " << damped << " measured " << measured << "; decay per period expected " << ratio
                                  << " measured " << peaks[1] / peaks[0]);
    CHECK(measured == doctest::Approx(damped).epsilon(0.03));
    CHECK(peaks[1] / peaks[0] == doctest::Approx(ratio).epsilon(0.05));
}

TEST_CASE("wheels: the load on each axle follows the centre of mass") {
    Sim s;
    add_floor(s);
    CarSetup k;
    k.com = {0.0f, 0.0f, -0.5f};  // towards the front
    k.frequency = 3.0f;           // little pitch, so the arms stay what they are drawn as
    const Car& c = add_car(s, k);
    s.run(8.0f);
    const float front = s.state(c.wheels[0].wheel)->load + s.state(c.wheels[1].wheel)->load;
    const float share = front / total_load(s, c);
    const float expected = (kHalfBase + 0.5f) / (2.0f * kHalfBase);
    MESSAGE("front share expected " << expected << " measured " << share);
    CHECK(share == doctest::Approx(expected).epsilon(0.01));
    CHECK(total_load(s, c) == doctest::Approx(kMass * kG).epsilon(0.01));
}

TEST_CASE("wheels: locked wheels stop a car in v^2 / (2 mu g)") {
    Sim s;
    add_floor(s);
    CarSetup k;
    k.mu = 0.9f;
    Car& c = add_car(s, k);
    s.run(3.0f);
    constexpr float kSpeed = 20.0f;
    s.world.get<RigidBody3D>(c.chassis)->velocity = {0.0f, 0.0f, -kSpeed};
    for (WheelConstraint& w : c.wheels) w.angularSpeed = kSpeed / kRadius;
    const float from = s.position(c.chassis).z;
    brake(c, 1e5f);
    s.run(6.0f);
    const float distance = from - s.position(c.chassis).z;
    const float expected = kSpeed * kSpeed / (2.0f * k.mu * kG);
    MESSAGE("braking distance expected " << expected << " measured " << distance);
    CHECK(distance == doctest::Approx(expected).epsilon(0.03));
    CHECK(length(s.velocity(c.chassis)) < 0.01f);
}

TEST_CASE("wheels: a braked car holds on a slope under atan(mu) and slides over it") {
    constexpr float kMu = 1.0f;
    for (const float degrees : {30.0f, 50.0f}) {
        const float a = degrees * kHalfTurn / 180.0f;
        Sim s;
        add_floor(s, {degrees, 0.0f, 0.0f});  // falls towards -Z
        CarSetup k;
        k.mu = kMu;
        k.frequency = 3.0f;
        k.damping = 0.7f;
        k.rotation = {degrees, 0.0f, 0.0f};
        const float ride = kRide + kRadius;
        k.at = {0.0f, ride * std::cos(a), ride * std::sin(a)};
        Car& c = add_car(s, k);
        brake(c, 1e5f);
        s.run(3.0f);
        const Vec3 from = s.position(c.chassis);
        const float speedFrom = length(s.velocity(c.chassis));
        if (degrees < 45.0f) {
            s.run(60.0f);
            const float drift = length(s.position(c.chassis) - from);
            MESSAGE("drift in 60 s on " << degrees << " degrees: " << drift << " m");
            CHECK(drift < 0.01f);
        } else {
            s.run(2.0f);
            const float gained = (length(s.velocity(c.chassis)) - speedFrom) / 2.0f;
            const float expected = kG * (std::sin(a) - kMu * std::cos(a));
            MESSAGE("slide acceleration expected " << expected << " measured " << gained);
            CHECK(gained == doctest::Approx(expected).epsilon(0.05));
        }
    }
}

TEST_CASE("wheels: a car pushed sideways rolls over past g * track / (2 h)") {
    for (const float factor : {0.85f, 1.15f}) {
        Sim s;
        add_floor(s);
        CarSetup k;
        k.mu = 4.0f;
        k.frequency = 6.0f;
        k.damping = 0.7f;
        k.com = {0.0f, 0.15f, 0.0f};
        const Car& c = add_car(s, k);
        s.run(3.0f);
        const float height = s.position(c.chassis).y + k.com.y;
        const float limit = kG * kHalfTrack / height;
        for (int i = 0; i < 120; ++i) {
            s.physics.apply_force(s.world, c.chassis, {kMass * limit * factor, 0.0f, 0.0f});
            s.step();
        }
        const float upright = s.axis(c.chassis, {0.0f, 1.0f, 0.0f}).y;
        MESSAGE("at " << factor << " of " << limit << " m/s^2 the up axis is " << upright);
        if (factor < 1.0f)
            CHECK(upright > 0.98f);
        else
            CHECK(upright < 0.7f);
    }
}

TEST_CASE("wheels: drive torque moves a car and a free wheel turns at road speed") {
    Sim s;
    add_floor(s);
    Car& c = add_car(s, CarSetup{});
    s.run(3.0f);
    for (int i = 2; i < 4; ++i) c.wheels[static_cast<std::size_t>(i)].driveTorque = 350.0f;
    s.run(2.0f);
    const float speed = -s.velocity(c.chassis).z;
    // 700 Nm on 0.35 m wheels push 2000 N; the four wheels add 4 I / r^2 of mass.
    const float expected = 700.0f / kRadius / (kMass + 4.0f / (kRadius * kRadius)) * 2.0f;
    MESSAGE("speed after 2 s of drive expected " << expected << " measured " << speed);
    CHECK(speed == doctest::Approx(expected).epsilon(0.03));
    CHECK(c.wheels[0].angularSpeed * kRadius == doctest::Approx(speed).epsilon(0.02));
    CHECK(s.state(c.wheels[2].wheel)->longitudinal > 500.0f);
    // Far more torque than the tyres hold: the wheels spin and the car takes mu g on the driven axle.
    for (int i = 2; i < 4; ++i) c.wheels[static_cast<std::size_t>(i)].driveTorque = 5000.0f;
    s.run(0.5f);
    CHECK(c.wheels[2].angularSpeed * kRadius > -s.velocity(c.chassis).z * 1.5f);
    CHECK(s.state(c.wheels[2].wheel)->slipRatio > 0.5f);
}

TEST_CASE("wheels: a vehicle that nothing drives sleeps, and a changed input or a lost wheel wakes it") {
    Sim s;
    add_floor(s);
    Car& c = add_car(s, CarSetup{});
    brake(c, 500.0f);
    s.run(5.0f);
    REQUIRE(s.physics.sleeping3d(c.chassis));
    const Vec3 asleepAt = s.position(c.chassis);
    s.run(2.0f);
    CHECK(s.physics.sleeping3d(c.chassis));
    CHECK(s.position(c.chassis).y == asleepAt.y);
    CHECK(s.state(c.wheels[0].wheel)->grounded);  // what it had when it fell asleep
    // (that of the moment it fell asleep, still settling under the sleep speed)
    CHECK(s.state(c.wheels[0].wheel)->load == doctest::Approx(kMass * kG / 4.0f).epsilon(0.02));

    brake(c, 0.0f);
    for (WheelConstraint& w : c.wheels) w.driveTorque = 100.0f;
    s.run(1.0f);
    CHECK_FALSE(s.physics.sleeping3d(c.chassis));
    CHECK(s.position(c.chassis).z < asleepAt.z - 0.1f);

    for (WheelConstraint& w : c.wheels) w.driveTorque = 0.0f;
    brake(c, 2000.0f);
    s.run(8.0f);
    REQUIRE(s.physics.sleeping3d(c.chassis));
    c.wheels.pop_back();
    s.step();
    CHECK_FALSE(s.physics.sleeping3d(c.chassis));
}

TEST_CASE("wheels: a sleeping vehicle wakes when its ground goes, moves or is pushed") {
    SUBCASE("destroyed") {
        Sim s;
        add_floor(s);
        const Car& c = add_car(s, CarSetup{});
        s.run(5.0f);
        REQUIRE(s.physics.sleeping3d(c.chassis));
        const float y = s.position(c.chassis).y;
        s.world.destroy(s.world.find("floor"));
        s.world.flush();
        s.run(0.5f);
        CHECK(s.position(c.chassis).y < y - 0.5f);
        CHECK_FALSE(s.state(c.wheels[0].wheel)->grounded);
    }
    SUBCASE("a dynamic slab under it is pushed") {
        Sim s;
        add_floor(s);
        const Entity slab = add_box(s.world, "slab", {0.0f, 0.1f, 0.0f}, {4.0f, 0.2f, 6.0f}, true);
        s.world.get<RigidBody3D>(slab)->mass = 500.0f;
        CarSetup k;
        k.at.y += 0.2f;
        Car& c = add_car(s, k);
        brake(c, 2000.0f);
        s.run(8.0f);
        INFO("speed " << length(s.velocity(c.chassis)) << " slab " << length(s.velocity(slab)) << " wheel "
                      << c.wheels[0].angularSpeed);
        REQUIRE(s.physics.sleeping3d(c.chassis));
        CHECK(s.physics.sleeping3d(slab));
        CHECK(s.state(c.wheels[0].wheel)->ground == slab);
        s.physics.apply_impulse(s.world, slab, {1500.0f, 0.0f, 0.0f});
        s.step();
        CHECK_FALSE(s.physics.sleeping3d(c.chassis));
    }
}

TEST_CASE("wheels: the ground a wheel stands on takes the weight, and what moves carries the car") {
    SUBCASE("a heavy car on a light dynamic slab, and a light car on a heavy one") {
        for (const float slabMass : {10.0f, 100000.0f}) {
            Sim s;
            add_floor(s);
            const Entity slab = add_box(s.world, "slab", {0.0f, 0.1f, 0.0f}, {4.0f, 0.2f, 6.0f}, true);
            s.world.get<RigidBody3D>(slab)->mass = slabMass;
            CarSetup k;
            k.at.y += 0.2f;
            const Car& c = add_car(s, k);
            s.run(6.0f);
            CHECK(s.position(c.chassis).y == doctest::Approx(kRide + kRadius + 0.2f).epsilon(0.05));
            CHECK(length(s.position(slab) - Vec3{0.0f, 0.1f, 0.0f}) < 0.1f);
            CHECK(length(s.velocity(c.chassis)) < 0.1f);
        }
    }
    SUBCASE("a kinematic platform") {
        Sim s;
        const Entity deck = add_box(s.world, "floor", {0.0f, -1.0f, 0.0f}, {200.0f, 2.0f, 200.0f}, false);
        s.world.add<RigidBody3D>(deck).type = BodyType::Kinematic;
        Car& c = add_car(s, CarSetup{});
        brake(c, 2000.0f);
        s.run(3.0f);
        s.world.get<RigidBody3D>(deck)->velocity = {0.0f, 0.0f, -3.0f};
        s.run(3.0f);
        CHECK(-s.velocity(c.chassis).z == doctest::Approx(3.0f).epsilon(0.02));
    }
}

TEST_CASE("wheels: a wheel that lands inside the ground still finds it, and a wall is no ground") {
    Sim s;
    add_floor(s);
    CarSetup k;
    k.at.y -= 0.35f;  // every anchor under the surface
    const Car& c = add_car(s, k);
    s.step();
    for (const WheelConstraint& w : c.wheels) CHECK(s.state(w.wheel)->grounded);
    float highest = 0.0f;
    for (int i = 0; i < 180; ++i) {
        s.step();
        highest = std::max(highest, s.position(c.chassis).y);
    }
    CHECK(highest < 1.8f);  // out again without being thrown
    CHECK(s.position(c.chassis).y == doctest::Approx(kRide + kRadius).epsilon(0.02));

    Sim wall;
    add_box(wall.world, "wall", {0.0f, 0.0f, 0.0f}, {50.0f, 0.2f, 50.0f}, false, {80.0f, 0.0f, 0.0f});
    CarSetup high;
    high.at = {0.0f, 1.0f, 0.0f};
    const Car& w = add_car(wall, high);
    wall.step();
    for (const WheelConstraint& q : w.wheels) CHECK_FALSE(wall.state(q.wheel)->grounded);
}

TEST_CASE("wheels: a chain with a wheeled body has no chain drag") {
    for (const bool wheeled : {false, true}) {
        Sim s;
        s.world.settings().gravity3D = {};
        std::vector<Entity> chain;
        for (int i = 0; i < 3; ++i) {
            chain.push_back(
                add_box(s.world, "link" + std::to_string(i), {0.0f, 5.0f, float(i) * 1.5f}, {0.5f, 0.5f, 1.0f}, true));
            s.world.get<RigidBody3D>(chain.back())->velocity = {0.0f, 0.0f, -4.0f};
        }
        for (int i = 1; i < 3; ++i) {
            Joint3D& j = s.world.add<Joint3D>(chain[std::size_t(i)]);
            j.connected = chain[std::size_t(i - 1)];
            j.anchor = {0.0f, 0.0f, -0.75f};
        }
        if (wheeled) {
            Car car;
            car.chassis = chain[0];
            WheelConstraint w;
            w.wheel = s.world.create("wheel", "wheel");
            w.chassis = chain[0];
            car.wheels.push_back(w);
            s.cars.push_back(car);
        }
        s.run(2.0f);
        if (wheeled)
            CHECK(s.velocity(chain[2]).z == doctest::Approx(-4.0f).epsilon(0.01));
        else
            CHECK(s.velocity(chain[2]).z > -2.0f);
    }
}

TEST_CASE("wheels: the same run whatever the job threads, and whatever order the wheels come in") {
    auto run = [](int threads, bool reversed) {
        const bool pool = threads >= 0;
        if (pool) REQUIRE(jobs::start(threads == 0 ? jobs::Settings::inline_jobs() : jobs::Settings::threads(threads)));
        Sha256 hash;
        {
            Sim s;
            add_floor(s);
            add_box(s.world, "crate", {0.8f, 0.3f, -9.0f}, {1.0f, 0.6f, 1.0f}, true);
            CarSetup k;
            add_car(s, k);
            if (reversed) std::reverse(s.cars[0].wheels.begin(), s.cars[0].wheels.end());
            for (WheelConstraint& w : s.cars[0].wheels) w.driveTorque = 250.0f;
            for (int i = 0; i < 240; ++i) {
                s.step();
                for (const char* id : {"car", "crate"}) {
                    const Vec3 p = s.position(s.world.find(id));
                    hash.update(&p, sizeof p);
                }
            }
        }
        if (pool) jobs::stop();
        return hash.finish_hex();
    };
    const std::string once = run(0, false);
    CHECK(run(1, false) == once);
    CHECK(run(8, false) == once);
    CHECK(run(0, true) == once);
}

TEST_CASE("wheels: a car saved at 30 m/s goes on after loading") {
    Sim s;
    add_floor(s);
    Car& c = add_car(s, CarSetup{});
    s.run(3.0f);
    s.world.get<RigidBody3D>(c.chassis)->velocity = {0.0f, 0.0f, -30.0f};
    for (WheelConstraint& w : c.wheels) w.angularSpeed = 30.0f / kRadius;
    s.run(1.0f);
    const std::string text = save_scene(s.world).dump();
    auto parsed = parse_json(text, "saved.scene.json");
    REQUIRE(parsed.ok());
    Sim t;
    REQUIRE(load_scene(t.world, parsed.value(), "saved.scene.json").ok());
    Car again = c;
    again.chassis = t.world.find("car");
    for (std::size_t i = 0; i < again.wheels.size(); ++i) {
        again.wheels[i].chassis = again.chassis;
        again.wheels[i].wheel = t.world.find("car_wheel" + std::to_string(i));
    }
    t.cars.push_back(again);
    s.run(1.0f);
    t.run(1.0f);
    CHECK(length(t.position(again.chassis) - s.position(c.chassis)) < 0.1f);
    CHECK(length(t.velocity(again.chassis) - s.velocity(c.chassis)) < 0.1f);
}

TEST_CASE("wheels: hostile values give no NaN and no flying car") {
    const float nan = std::numeric_limits<float>::quiet_NaN();
    const float inf = std::numeric_limits<float>::infinity();
    for (const float bad : {nan, inf, -inf, 1e38f, -1e38f, 0.0f, -1.0f}) {
        Sim s;
        add_floor(s);
        add_car(s, CarSetup{});
        std::vector<WheelConstraint>& w = s.cars[0].wheels;
        w[0].radius = w[0].restLength = w[0].inertia = w[0].driveTorque = w[0].brakeTorque = w[0].grip = bad;
        w[1].suspension = {bad, bad, bad, bad, bad, bad};
        w[1].angularSpeed = w[1].antiRollStiffness = w[1].nominalLoad = bad;
        w[1].antiRollPartner = w[0].wheel;
        w[2].anchor = {bad, bad, bad};
        w[2].up = {bad, 1.0f, 0.0f};
        w[2].tyre.longitudinal = {{bad, bad}, {bad, bad}};
        w[2].tyre.lateral.clear();
        w[2].tyre.loadSensitivity = bad;
        w[3].suspension.stiffness = 1e12f;  // far too stiff for the step
        w.push_back(w[3]);                  // the same wheel twice
        for (int i = 0; i < 60; ++i) {
            s.handed = w;
            s.physics.set_wheels(s.handed);
            s.physics.step(s.world, kDt);
        }
        const Vec3 p = s.position(s.cars[0].chassis);
        const Vec3 v = s.velocity(s.cars[0].chassis);
        CHECK(std::isfinite(p.x));
        CHECK(std::isfinite(p.y));
        CHECK(std::isfinite(p.z));
        CHECK(std::isfinite(v.x));
        CHECK(std::isfinite(v.y));
        CHECK(std::isfinite(v.z));
        for (const WheelState& st : s.physics.wheel_states()) {
            CHECK(std::isfinite(st.load));
            CHECK(std::isfinite(st.angularSpeed));
            CHECK(std::isfinite(st.force.x + st.force.y + st.force.z));
        }
    }
}

TEST_CASE("3d centre of mass: a free body turns about it") {
    Sim s;
    const Entity e = add_box(s.world, "e", {0.0f, 5.0f, 0.0f}, {1.0f, 1.0f, 1.0f}, true);
    RigidBody3D& rb = *s.world.get<RigidBody3D>(e);
    rb.gravityScale = 0.0f;
    rb.centerOfMass = {0.5f, 0.0f, 0.0f};
    rb.angularVelocity = {0.0f, 0.0f, 90.0f};
    s.run(1.0f);
    // A quarter turn about (0.5, 5, 0): the entity goes from its left to under it.
    CHECK(s.position(e).x == doctest::Approx(0.5f).epsilon(0.01));
    CHECK(s.position(e).y == doctest::Approx(4.5f).epsilon(0.01));
    CHECK(length(s.velocity(e)) < 1e-3f);

    // A force at the centre of mass pushes without turning; at the collider's centre it turns too.
    const Entity f = add_box(s.world, "f", {10.0f, 5.0f, 0.0f}, {1.0f, 1.0f, 1.0f}, true);
    s.world.get<RigidBody3D>(f)->gravityScale = 0.0f;
    s.world.get<RigidBody3D>(f)->centerOfMass = {0.5f, 0.0f, 0.0f};
    s.step();
    s.physics.apply_force_at_point(s.world, f, {0.0f, 100.0f, 0.0f}, {10.5f, 5.0f, 0.0f});
    s.step();
    CHECK(std::fabs(s.world.get<RigidBody3D>(f)->angularVelocity.z) < 1e-4f);
    s.physics.apply_force_at_point(s.world, f, {0.0f, 100.0f, 0.0f}, {10.0f, 5.0f, 0.0f});
    s.step();
    CHECK(s.world.get<RigidBody3D>(f)->angularVelocity.z < -1.0f);
}

TEST_CASE("3d centre of mass: outside its base a box tips over, inside it rests and sleeps") {
    Sim s;
    add_floor(s);
    const Entity outside = add_box(s.world, "outside", {0.0f, 0.5f, 0.0f}, {1.0f, 1.0f, 1.0f}, true);
    const Entity inside = add_box(s.world, "inside", {5.0f, 0.5f, 0.0f}, {1.0f, 1.0f, 1.0f}, true);
    s.world.get<RigidBody3D>(outside)->centerOfMass = {0.8f, 0.0f, 0.0f};
    s.world.get<RigidBody3D>(inside)->centerOfMass = {0.3f, -0.3f, 0.0f};
    s.run(4.0f);
    CHECK(s.axis(outside, {0.0f, 1.0f, 0.0f}).y < 0.1f);
    CHECK(s.axis(inside, {0.0f, 1.0f, 0.0f}).y > 0.999f);
    CHECK(s.position(inside).y == doctest::Approx(0.5f).epsilon(0.01));
    CHECK(s.physics.sleeping3d(inside));
}

TEST_CASE("3d centre of mass: a joint's anchor stays where it is, also when the centre of mass moves") {
    Sim s;
    const Entity e = add_box(s.world, "e", {0.0f, 5.0f, 0.0f}, {0.4f, 0.4f, 0.4f}, true);
    s.world.get<RigidBody3D>(e)->centerOfMass = {1.0f, 0.0f, 0.0f};
    Joint3D& joint = s.world.add<Joint3D>(e);
    joint.type = JointType3D::Hinge;
    joint.axis = {0.0f, 0.0f, 1.0f};
    s.run(0.35f);
    CHECK(length(s.position(e) - Vec3{0.0f, 5.0f, 0.0f}) < 0.01f);
    CHECK(s.axis(e, {1.0f, 0.0f, 0.0f}).y < -0.3f);  // it swings down like a pendulum
    s.world.get<RigidBody3D>(e)->centerOfMass = {0.5f, 0.0f, 0.0f};
    s.run(1.0f);
    CHECK(length(s.position(e) - Vec3{0.0f, 5.0f, 0.0f}) < 0.02f);
}

TEST_CASE("3d inertiaScale: multiplies the inertia about each of the body's own axes") {
    Sim s;
    const Entity plain = add_box(s.world, "plain", {0.0f, 5.0f, 0.0f}, {1.0f, 1.0f, 1.0f}, true);
    const Entity heavy = add_box(s.world, "heavy", {5.0f, 5.0f, 0.0f}, {1.0f, 1.0f, 1.0f}, true);
    // A sphere lying on its side: its own y axis is the world's z.
    const Entity ball = add_box(s.world, "ball", {10.0f, 5.0f, 0.0f}, {1.0f, 1.0f, 1.0f}, true, {90.0f, 0.0f, 0.0f});
    s.world.get<Collider3D>(ball)->shape = ColliderShape3D::Sphere;
    s.world.get<RigidBody3D>(heavy)->inertiaScale = {1.0f, 2.0f, 1.0f};
    s.world.get<RigidBody3D>(ball)->inertiaScale = {1.0f, 4.0f, 1.0f};
    s.world.get<RigidBody3D>(ball)->rollWithMotion = false;  // a rigid sphere, which torques turn
    for (const Entity e : {plain, heavy, ball}) {
        s.world.get<RigidBody3D>(e)->gravityScale = 0.0f;
        s.world.get<RigidBody3D>(e)->angularDamping = 0.0f;
    }
    s.step();
    for (int i = 0; i < 30; ++i) {
        for (const Entity e : {plain, heavy}) s.physics.apply_torque(s.world, e, {0.0f, 1.0f, 0.0f});
        s.physics.apply_torque(s.world, ball, {0.0f, 0.0f, 1.0f});
        s.step();
    }
    const float free = s.world.get<RigidBody3D>(plain)->angularVelocity.y;
    CHECK(free > 1.0f);
    CHECK(s.world.get<RigidBody3D>(heavy)->angularVelocity.y == doctest::Approx(free / 2.0f).epsilon(0.01));
    // Solid sphere (2/5 m r^2 = 0.1) against the cube (m s^2 / 6), then four times that about its own y.
    CHECK(s.world.get<RigidBody3D>(ball)->angularVelocity.z ==
          doctest::Approx(free * (1.0f / 6.0f) / 0.1f / 4.0f).epsilon(0.01));
}

TEST_CASE("wheels: Physics::sleeping answers for 2D bodies too") {
    Sim s;
    const Entity floor = s.world.create("floor2d", "floor2d");
    s.world.add<Collider2D>(floor).size = {1000.0f, 20.0f};
    const Entity box = s.world.create("box2d", "box2d");
    s.world.get<Transform>(box)->position = {0.0f, 20.0f, 0.0f};
    s.world.add<Collider2D>(box).size = {20.0f, 20.0f};
    s.world.add<RigidBody2D>(box);
    s.step();
    CHECK_FALSE(s.physics.sleeping(box));
    s.run(3.0f);
    CHECK(s.physics.sleeping(box));
    CHECK_FALSE(s.physics.sleeping(floor));
}

TEST_CASE("wheels: kerbs, seams of a heightfield, a rebase, a teleport and a disabled chassis") {
    SUBCASE("a 5 cm kerb at 5 m/s lifts the car without launching it") {
        for (const WheelCast cast : {WheelCast::Ray, WheelCast::Sphere}) {
            Sim s;
            add_floor(s);
            add_box(s.world, "kerb", {0.0f, 0.025f, -26.0f}, {20.0f, 0.05f, 40.0f}, false);
            CarSetup k;
            k.cast = cast;
            Car& c = add_car(s, k);
            s.run(3.0f);
            s.world.get<RigidBody3D>(c.chassis)->velocity = {0.0f, 0.0f, -5.0f};
            for (WheelConstraint& w : c.wheels) w.angularSpeed = 5.0f / kRadius;
            float highest = 0.0f;
            for (int i = 0; i < 240; ++i) {
                s.step();
                highest = std::max(highest, s.position(c.chassis).y);
            }
            CHECK(s.position(c.chassis).z < -10.0f);
            CHECK(highest < kRide + kRadius + 0.15f);
            CHECK(s.position(c.chassis).y == doctest::Approx(kRide + kRadius + 0.05f).epsilon(0.05));
        }
    }
    SUBCASE("a flat heightfield rides like a flat box: nothing jumps where its triangles and cells meet") {
        Sim s, t;
        add_floor(s);
        const Entity ground = t.world.create("ground", "ground");
        t.world.add<Collider3D>(ground).shape = ColliderShape3D::Heightfield;
        Heightfield3D& h = t.world.add<Heightfield3D>(ground);
        h.rows = h.columns = 81;
        h.cellSize = {1.0f, 1.0f};
        const std::vector<float> flat(81 * 81, 0.0f);
        h.heights.assign(flat.data(), flat.size());
        for (Sim* sim : {&s, &t}) {
            Car& c = add_car(*sim, CarSetup{});
            sim->run(3.0f);
            sim->world.get<RigidBody3D>(c.chassis)->velocity = {3.0f, 0.0f, -10.0f};  // across the cells' diagonals
            for (WheelConstraint& w : c.wheels) w.angularSpeed = 10.0f / kRadius;
        }
        for (int i = 0; i < 120; ++i) {
            s.step();
            t.step();
            CHECK(length(t.position(t.cars[0].chassis) - s.position(s.cars[0].chassis)) < 0.02f);
        }
    }
    SUBCASE("a floating origin rebase changes nothing") {
        Sim s, t;
        for (Sim* sim : {&s, &t}) {
            add_floor(*sim);
            Car& c = add_car(*sim, CarSetup{});
            sim->run(3.0f);
            sim->world.get<RigidBody3D>(c.chassis)->velocity = {0.0f, 0.0f, -10.0f};
            for (WheelConstraint& w : c.wheels) w.angularSpeed = 10.0f / kRadius;
            sim->run(0.5f);
        }
        const Vec3 offset{512.0f, 0.0f, -256.0f};
        t.world.rebase(offset);
        t.physics.origin_shifted(t.world, offset);
        s.run(1.0f);
        t.run(1.0f);
        const Entity a = s.cars[0].chassis, b = t.cars[0].chassis;
        CHECK(length(t.position(b) + offset - s.position(a)) < 0.01f);
        CHECK(length(t.velocity(b) - s.velocity(a)) < 0.01f);
    }
    SUBCASE("teleport of a sleeping car, then a disabled chassis") {
        Sim s;
        add_floor(s);
        const Car& c = add_car(s, CarSetup{});
        s.run(8.0f);
        REQUIRE(s.physics.sleeping(c.chassis));
        s.world.get<Transform>(c.chassis)->position.y += 2.0f;
        s.step();
        CHECK_FALSE(s.physics.sleeping(c.chassis));
        CHECK_FALSE(s.state(c.wheels[0].wheel)->grounded);
        s.run(8.0f);
        CHECK(s.position(c.chassis).y == doctest::Approx(kRide + kRadius).epsilon(0.02));
        CHECK(s.state(c.wheels[0].wheel)->grounded);
        s.world.set_active(c.chassis, false);
        s.step();
        for (const WheelState& w : s.physics.wheel_states()) CHECK_FALSE(w.grounded);
        s.world.set_active(c.chassis, true);
        s.run(3.0f);
        CHECK(s.state(c.wheels[0].wheel)->grounded);
    }
}
