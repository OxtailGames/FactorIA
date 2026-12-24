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
#include "fa/scene/voxel_volume.h"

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
    float antiRollFront = 0.0f, antiRollRear = 0.0f;  // N/m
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
    explicit Sim(int subSteps = PhysicsSettings{}.subSteps) {
        PhysicsSettings settings;
        settings.subSteps = subSteps;
        physics.init(settings);
    }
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
    for (std::size_t w = 0; w < car.wheels.size(); ++w) {
        const float bar = w < 2 ? k.antiRollFront : k.antiRollRear;
        if (bar <= 0.0f) continue;
        car.wheels[w].antiRollPartner = car.wheels[w ^ 1].wheel;
        car.wheels[w].antiRollStiffness = bar;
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

TEST_CASE("wheels: a lock between two wheels holds them together up to its torque") {
    // The rear left wheel is on a slippery tyre; both rear wheels get the same drive torque.
    const auto drive = [](float lockTorque, float& slippery, float& gripping) {
        Sim s;
        add_floor(s);
        Car& c = add_car(s, CarSetup{});
        c.wheels[2].tyre = flat_tyre(0.05f);
        s.run(3.0f);
        for (std::size_t i = 2; i < 4; ++i) c.wheels[i].driveTorque = 600.0f;
        if (lockTorque > 0.0f) {
            c.wheels[2].lockPartner = c.wheels[3].wheel;
            c.wheels[2].lockTorque = lockTorque;
        }
        s.run(1.5f);
        slippery = c.wheels[2].angularSpeed;
        gripping = c.wheels[3].angularSpeed;
        return -s.velocity(c.chassis).z;
    };
    float slippery = 0.0f, gripping = 0.0f;
    const float open = drive(0.0f, slippery, gripping);
    CHECK(slippery > 3.0f * gripping);  // the slippery wheel spins away with its torque
    const float limited = drive(200.0f, slippery, gripping);
    CHECK(limited > open * 1.1f);
    CHECK(slippery > gripping);  // 200 Nm are not enough to hold them
    const float locked = drive(1.0e9f, slippery, gripping);
    CHECK(slippery == doctest::Approx(gripping).epsilon(0.01));
    CHECK(locked > limited * 1.1f);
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
        const CarSetup setup;
        const Car& c = add_car(s, setup);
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
    // More awake bodies than the pair scan's threshold for jobs (256), with crates for some of them to run into.
    constexpr int kColumns = 15, kRows = 18;
    auto run = [](int threads, bool reversed) {
        REQUIRE(jobs::start(threads == 0 ? jobs::Settings::inline_jobs() : jobs::Settings::threads(threads)));
        Sha256 hash;
        auto add = [&](const auto& value) { hash.update(&value, sizeof value); };
        {
            Sim s;
            add_floor(s);
            for (int i = 0; i < kColumns * kRows; ++i) {
                CarSetup k;
                k.name = "car" + std::to_string(1000 + i);
                k.at.x = static_cast<float>(i % kColumns) * 3.0f;
                k.at.z = static_cast<float>(i / kColumns) * 6.0f;
                k.antiRollFront = k.antiRollRear = 15000.0f;
                k.cast = i % 2 ? WheelCast::Sphere : WheelCast::Ray;
                Car& c = add_car(s, k);
                for (WheelConstraint& w : c.wheels) w.driveTorque = 150.0f + static_cast<float>(i % 7) * 50.0f;
                if (i % 9 == 0)
                    add_box(s.world, "crate" + std::to_string(i), {k.at.x + 0.8f, 0.2f, k.at.z - 3.0f},
                            {0.6f, 0.4f, 0.6f}, true);
            }
            for (int i = 0; i < 90; ++i) {
                s.handed.clear();
                for (const Car& c : s.cars) s.handed.insert(s.handed.end(), c.wheels.begin(), c.wheels.end());
                if (reversed) std::reverse(s.handed.begin(), s.handed.end());
                s.world.events().clear();
                s.physics.set_wheels(s.handed);
                s.physics.step(s.world, kDt);
                std::size_t wheel = 0;  // the states come in id order, which is the order the cars were made in
                const std::vector<WheelState>& states = s.physics.wheel_states();
                REQUIRE(states.size() == s.cars.size() * 4);
                for (Car& c : s.cars)
                    for (WheelConstraint& w : c.wheels) w.angularSpeed = states[wheel++].angularSpeed;
                s.world.advance_clock(kDt);
                s.world.flush();
                for (const Car& c : s.cars) {
                    add(s.position(c.chassis));
                    add(s.world.get<Transform>(c.chassis)->rotation);
                }
                for (const WheelState& st : states) {
                    add(st.grounded);
                    add(st.point);
                    add(st.normal);
                    add(st.compression);
                    add(st.load);
                    add(st.slipRatio);
                    add(st.slipAngle);
                    add(st.angularSpeed);
                    add(st.longitudinal);
                    add(st.lateral);
                    add(st.force);
                }
            }
        }
        jobs::stop();
        return hash.finish_hex();
    };
    const std::string once = run(0, false);
    CHECK(run(1, false) == once);
    CHECK(run(8, false) == once);
    CHECK(run(8, true) == once);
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
        const CarSetup setup;
        const Car& c = add_car(s, setup);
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

TEST_CASE("wheels: a sleeping car keeps its anti-roll partners when the set of wheels changes") {
    // Car "b" is compared with a run where the other car never existed. A box dropped on it wakes it inside a step,
    // when its wheels have not been looked at since it fell asleep and the list has been made again.
    auto run = [](const char* other, bool destroyed) {
        Sim s;
        add_floor(s);
        CarSetup k;
        k.antiRollFront = k.antiRollRear = 30000.0f;
        auto park = [&](const std::string& name, float x) {
            k.name = name;
            k.at.x = x;
            brake(add_car(s, k), 2000.0f);
        };
        if (other && destroyed) park(other, -20.0f);
        park("b", 0.0f);
        s.run(8.0f);
        for (const Car& c : s.cars) REQUIRE(s.physics.sleeping3d(c.chassis));
        if (other && destroyed) {
            for (const WheelConstraint& w : s.cars[0].wheels) s.world.destroy(w.wheel);
            s.world.destroy(s.cars[0].chassis);
            s.world.flush();
            s.cars.erase(s.cars.begin());
        } else if (other) {
            park(other, -20.0f);  // awake and settling, its wheels before b's in the list
        }
        const Car b =
            *std::find_if(s.cars.begin(), s.cars.end(), [&](const Car& c) { return c.chassis == s.world.find("b"); });
        s.step();
        REQUIRE(s.physics.sleeping3d(b.chassis));
        const Entity box = add_box(s.world, "box", {0.7f, 2.0f, -1.0f}, {0.5f, 0.5f, 0.5f}, true);
        s.world.get<RigidBody3D>(box)->mass = 200.0f;
        bool woke = false;
        std::vector<float> seen;
        for (int i = 0; i < 90; ++i) {
            s.step();
            woke = woke || !s.physics.sleeping3d(b.chassis);
            const Vec3 p = s.position(b.chassis), v = s.velocity(b.chassis);
            const Vec3 r = s.world.get<Transform>(b.chassis)->rotation;
            seen.insert(seen.end(), {p.x, p.y, p.z, r.x, r.y, r.z, v.x, v.y, v.z});
            for (const WheelConstraint& w : b.wheels) {
                const WheelState& st = *s.state(w.wheel);
                seen.insert(seen.end(), {st.compression, st.load, st.angularSpeed, st.force.x, st.force.y, st.force.z});
            }
        }
        CHECK(woke);
        for (const float f : seen) REQUIRE(std::isfinite(f));
        return seen;
    };
    const std::vector<float> alone = run(nullptr, false);
    SUBCASE("the car before it in the list is destroyed") { CHECK(run("a", true) == alone); }
    SUBCASE("a car that sorts before it is added") { CHECK(run("a", false) == alone); }
}

namespace {

enum class WalledGround { Mesh, LowMesh, Heightfield, Voxels };

// Flat ground at y = 0 with, when `wall`, a side along the right wheels made of the same collider.
void add_walled_ground(World& world, WalledGround kind, bool wall) {
    const Entity e = world.create("ground", "ground");
    if (kind == WalledGround::Mesh || kind == WalledGround::LowMesh) {
        // The low one's top is under the ball's centre: the ball swept down meets its edge first, near its equator.
        const float x = kind == WalledGround::Mesh ? 1.0f : 0.8f + 0.34f;
        const float height = kind == WalledGround::Mesh ? 3.0f : 0.4f;
        MeshInput in;
        in.positions = {-10, 0, -10, -10, 0, 10, 10, 0, 10, 10, 0, -10};
        in.indices = {0, 1, 2, 0, 2, 3};
        if (wall) {
            in.positions.insert(in.positions.end(), {x, 0, -10, x, height, -10, x, height, 10, x, 0, 10});
            in.indices.insert(in.indices.end(), {4, 5, 6, 4, 6, 7});
        }
        in.hasIndices = true;
        auto mesh = world.meshes().create(in);
        REQUIRE(mesh.ok());
        Collider3D& c = world.add<Collider3D>(e);
        c.shape = ColliderShape3D::Mesh;
        c.mesh = mesh.value();
    } else if (kind == WalledGround::Heightfield) {
        world.add<Collider3D>(e).shape = ColliderShape3D::Heightfield;
        Heightfield3D& h = world.add<Heightfield3D>(e);
        h.rows = h.columns = 21;
        h.cellSize = {1.0f, 1.0f};
        std::vector<float> heights(21 * 21, 0.0f);
        if (wall)  // from x = 1 up 5 m over one cell
            for (std::size_t i = 0; i < heights.size(); ++i)
                if (i % 21 >= 12) heights[i] = 5.0f;
        h.heights.assign(heights.data(), heights.size());
    } else {
        world.get<Transform>(e)->position = {-10.0f, -1.0f, -10.0f};
        VoxelVolume& v = world.add<VoxelVolume>(e);
        v.voxelSize = 0.5f;
        v.collision = true;
        REQUIRE(voxel_volume_create(v, {40, 8, 40}).ok());
        REQUIRE(voxel_volume_box(v, {0, 0, 0}, {39, 1, 39}, 1).ok());
        if (wall) REQUIRE(voxel_volume_box(v, {22, 2, 0}, {22, 7, 39}, 1).ok());  // from x = 1
    }
}

}  // namespace

TEST_CASE("wheels: a sphere pressed against a wall of the floor's own collider still finds the floor") {
    for (const WalledGround kind :
         {WalledGround::Mesh, WalledGround::LowMesh, WalledGround::Heightfield, WalledGround::Voxels}) {
        CAPTURE(static_cast<int>(kind));
        std::vector<float> loads[2];
        Vec3 rest[2];
        for (const int wall : {0, 1}) {
            Sim s;
            add_walled_ground(s.world, kind, wall != 0);
            CarSetup k;
            k.cast = WheelCast::Sphere;
            const Car& c = add_car(s, k);
            s.step();
            for (const WheelConstraint& w : c.wheels) CHECK(s.state(w.wheel)->grounded);  // from the first cast
            for (int i = 0; i < 300; ++i) {
                s.physics.apply_force(s.world, c.chassis, {});  // kept awake
                s.step();
            }
            rest[wall] = {s.axis(c.chassis, {0.0f, 1.0f, 0.0f}).x, s.position(c.chassis).y, 0.0f};
            for (const WheelConstraint& w : c.wheels) {
                const WheelState* st = s.state(w.wheel);
                REQUIRE(st);
                CHECK(st->grounded);
                CHECK(st->normal.y == doctest::Approx(1.0f));
                loads[wall].push_back(st->load);
            }
        }
        for (std::size_t i = 0; i < 4; ++i) CHECK(loads[1][i] == doctest::Approx(loads[0][i]).epsilon(0.03));
        CHECK(std::fabs(rest[1].x - rest[0].x) < 0.005f);  // no lean
        CHECK(std::fabs(rest[1].y - rest[0].y) < 0.01f);   // and no sag
    }
}

TEST_CASE("wheels: an anti-roll bar lessens the lean and moves load across its axle") {
    struct Run {
        float lean, front, rear;  // the up axis towards +x, and the right wheel's load over the left's per axle
        float loads[4], compression[4];
    };
    auto run = [](float barFront, float barRear, float push) {
        Sim s;
        add_floor(s);
        CarSetup k;
        k.antiRollFront = barFront;
        k.antiRollRear = barRear;
        const Car& c = add_car(s, k);
        for (int i = 0; i < 360; ++i) {
            s.physics.apply_force(s.world, c.chassis, {kMass * kG * push, 0.0f, 0.0f});
            s.step();
        }
        Run r{};
        for (std::size_t i = 0; i < 4; ++i) {
            r.loads[i] = s.state(c.wheels[i].wheel)->load;
            r.compression[i] = s.state(c.wheels[i].wheel)->compression;
        }
        r.lean = s.axis(c.chassis, {0.0f, 1.0f, 0.0f}).x;
        r.front = r.loads[1] - r.loads[0];
        r.rear = r.loads[3] - r.loads[2];
        return r;
    };
    constexpr float kBar = 25000.0f, kPush = 0.3f;
    const Run still = run(0.0f, 0.0f, 0.0f), stillBars = run(kBar, kBar, 0.0f);
    for (std::size_t i = 0; i < 4; ++i) {  // both wheels of an axle alike: the bar adds nothing
        CHECK(stillBars.loads[i] == doctest::Approx(still.loads[i]).epsilon(1e-3));
        CHECK(stillBars.compression[i] == doctest::Approx(still.compression[i]).epsilon(1e-3));
    }
    const Run none = run(0.0f, 0.0f, kPush), both = run(kBar, kBar, kPush), front = run(kBar, 0.0f, kPush);
    MESSAGE("lean " << none.lean << " / " << both.lean << " with bars; transfer front, rear " << none.front << ", "
                    << none.rear << " / front bar only " << front.front << ", " << front.rear);
    CHECK(none.lean > 0.02f);  // pushed to +x, the body rolls that way and the right wheels carry more
    CHECK(both.lean > 0.0f);
    CHECK(both.lean < none.lean * 0.6f);
    CHECK(none.front > 500.0f);
    CHECK(none.rear > 500.0f);
    CHECK(front.front > none.front * 1.15f);  // the stiffer axle takes more of the transfer, the other less
    CHECK(front.rear < none.rear * 0.85f);
    // Over the two axles, what the moment about the contacts asks for: the push and the body's weight shifted by the
    // lean, both at the centre of mass's height. So the bars move less load in all, leaning less.
    for (const Run* r : {&none, &both, &front}) {
        const float expected = 2.0f * kMass * kG * (kPush + r->lean) * (kRide + kRadius) / (2.0f * kHalfTrack);
        CHECK(r->front + r->rear == doctest::Approx(expected).epsilon(0.02));
    }
}

TEST_CASE("wheels: a spring too stiff for the step is softened without a fall in the force at the bump stop") {
    // One step of 1/30 with no sub-steps and no gravity, at rest at each height: the load is the spring's force.
    auto force_at = [](float stiffness, float bar, float height) {
        Sim s(1);
        s.world.settings().gravity3D = {};
        add_floor(s);
        CarSetup k;
        k.at.y = height;
        k.antiRollFront = k.antiRollRear = bar;
        Car& c = add_car(s, k);
        for (WheelConstraint& w : c.wheels) {
            w.anchor.y = -0.4f;
            w.suspension = {stiffness, 0.0f, 0.0f, kTravel, 0.05f, 0.0f};
        }
        s.handed = c.wheels;
        s.physics.set_wheels(s.handed);
        s.physics.step(s.world, 1.0f / 30.0f);
        return s.physics.wheel_states().front().load;
    };
    for (const float bar : {0.0f, 40000.0f}) {
        for (float stiffness = 2000.0f; stiffness < 2e8f; stiffness *= 2.0f) {
            float last = 0.0f;
            for (int i = 0; i <= 56; ++i) {  // compression 0.01 to 0.29 m, the stop from 0.15
                const float compression = 0.01f + 0.005f * static_cast<float>(i);
                const float force = force_at(stiffness, bar, 0.95f - compression);
                CAPTURE(stiffness);
                CAPTURE(bar);
                CAPTURE(compression);
                REQUIRE(force >= last * 0.999f);
                last = force;
            }
            CHECK(last > 0.0f);
        }
    }
}
