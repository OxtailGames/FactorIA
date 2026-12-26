// The 3D physics put back to an earlier step (fa/physics/snapshot.h): a scene with a bit of everything the solver keeps
// between steps runs, is captured, runs on for 300 steps, goes back and runs the same 300 steps again. Every step has the
// same physics state, the same contact events (impulses included) and the same navigation path, with and without threads.
#include <doctest.h>

#include <cmath>
#include <cstddef>
#include <cstdint>
#include <cstdio>
#include <cstring>
#include <string>
#include <utility>
#include <vector>

#include "fa/core/jobs.h"
#include "fa/physics/physics.h"
#include "fa/physics/snapshot.h"
#include "fa/physics/wheels.h"
#include "fa/scene/components.h"
#include "fa/scene/serialize.h"
#include "fa/scene/terrain.h"
#include "fa/scene/voxel_volume.h"
#include "fa/scene/world_snapshot.h"

using namespace fa;

// test_physics3d_alloc.cpp replaces operator new for this executable and counts.
std::size_t fa_test_allocations();
std::size_t fa_test_live_blocks();

namespace {

constexpr float kDt = 1.0f / 60.0f;
constexpr int kWarmUp = 120;    // steps before the capture
constexpr int kReplay = 300;    // steps compared after it
constexpr int kPileSize = 270;  // past the rows (256) at which the pair search goes to the job threads

std::uint32_t bits(float f) {
    std::uint32_t out = 0;
    std::memcpy(&out, &f, sizeof out);
    return out;
}

struct StepRecord {
    PhysicsStateHash state;
    std::vector<std::string> events;
};

// What the game keeps beside the physics. The World's own copy (entities and components) is another module's job: here
// the components the physics writes are copied by hand, and what a script and the vehicle system would keep.
struct Saved {
    std::vector<std::pair<Entity, Transform>> transforms;
    std::vector<std::pair<Entity, RigidBody3D>> bodies;
    std::vector<std::pair<Entity, CharacterController3D>> characters;
    std::vector<std::pair<Entity, Joint3D>> joints;
    std::vector<std::pair<Entity, NavMesh3D>> navs;
    std::vector<WheelConstraint> wheels;
    int step = 0;
};

struct Scene {
    World world;
    Physics physics;
    std::vector<WheelConstraint> wheels;  // the vehicle system's: the angular speed goes back to the solver
    std::vector<std::string> events;      // of the last step
    int step = 0;                         // a script's clock
    Entity doll, sleeper, ball, hanger, rope, car, walker, gate, probe;

    int pile = 0;  // bodies in a pen, for the thread paths

    Scene() {
        ensure_builtin_components();
        physics.init(PhysicsSettings{});
    }

    Entity box(const std::string& id, Vec3 pos, Vec3 size, bool dynamic) {
        const Entity e = world.create(id, id);
        world.get<Transform>(e)->position = pos;
        world.add<Collider3D>(e).size = size;
        if (dynamic) world.add<RigidBody3D>(e);
        return e;
    }
    Entity round(const std::string& id, Vec3 pos, float radius) {
        const Entity e = world.create(id, id);
        world.get<Transform>(e)->position = pos;
        Collider3D& c = world.add<Collider3D>(e);
        c.shape = ColliderShape3D::Sphere;
        c.radius = radius;
        world.add<RigidBody3D>(e);
        return e;
    }
    Entity limb(const std::string& id, Vec3 pos, Entity parent, Vec3 anchor) {
        const Entity e = world.create(id, id);
        world.get<Transform>(e)->position = pos;
        Collider3D& c = world.add<Collider3D>(e);
        c.shape = ColliderShape3D::Capsule;
        c.radius = 0.15f;
        c.height = 0.7f;
        c.noCollideGroup = "doll";
        world.add<RigidBody3D>(e).mass = 3.0f;
        if (parent) {
            Joint3D& j = world.add<Joint3D>(e);
            j.type = JointType3D::Ball;
            j.connected = parent;
            j.anchor = anchor;
            j.axis = {0, 1, 0};
            j.swingLimit = 60.0f;
            j.twistLowerLimit = -30.0f;
            j.twistUpperLimit = 30.0f;
            j.motorHertz = 2.0f;  // powered: it holds its pose, and a script changes the pose
        }
        return e;
    }

    void build() {
        {  // terrain: flat in the middle, bumps to the east where the car drives
            const Entity e = world.create("terrain", "terrain");
            Heightfield3D& h = world.add<Heightfield3D>(e);
            h.rows = 49;
            h.columns = 49;
            h.cellSize = {2.0f, 2.0f};
            std::vector<float> heights(49 * 49, 0.0f);
            for (int r = 0; r < 49; ++r)
                for (int c = 34; c < 49; ++c)
                    heights[static_cast<std::size_t>(r * 49 + c)] = 0.12f * static_cast<float>((r * 7 + c * 3) % 5);
            h.heights.assign(heights.data(), heights.size());
            world.add<Collider3D>(e).shape = ColliderShape3D::Heightfield;
        }
        for (int tower = 0; tower < 3; ++tower)
            for (int i = 0; i < 4; ++i)
                box("tower" + std::to_string(tower) + "_" + std::to_string(i),
                    {-10.0f + 3.0f * float(tower), 0.5f + 1.0f * float(i), -6.0f}, {1, 1, 1}, true);
        // an island that falls asleep before the capture and is woken by a ball after it
        sleeper = box("sleeper0", {-20, 0.5f, 10}, {1, 1, 1}, true);
        box("sleeper1", {-20, 1.5f, 10}, {1, 1, 1}, true);
        box("sleeper2", {-20, 2.5f, 10}, {1, 1, 1}, true);
        ball = round("ball", {-20, 0.5f, -1}, 0.5f);
        world.get<RigidBody3D>(ball)->velocity = {0, 0, 3.0f};
        world.get<RigidBody3D>(ball)->rollingFriction = 0.0f;
        // a weight on a rope that a falling crate breaks, after the capture
        hanger = box("hanger", {-4, 3, 8}, {1, 0.4f, 1}, true);
        {
            Joint3D& j = world.add<Joint3D>(hanger);
            j.type = JointType3D::Fixed;
            j.breakForce = 400.0f;
            rope = hanger;
        }
        world.get<RigidBody3D>(box("crate", {-4, 30, 8}, {1, 1, 1}, true))->mass = 20.0f;
        {  // a chain of hinges that swings down
            Entity prev = kNullEntity;
            for (int i = 0; i < 6; ++i) {
                const Entity link =
                    box("link" + std::to_string(i), {4.0f + 0.6f * float(i), 6, 8}, {0.5f, 0.15f, 0.3f}, true);
                Joint3D& j = world.add<Joint3D>(link);
                j.connected = prev;
                j.anchor = {-0.6f, 0, 0};  // (scaled by the Transform, not by the collider)
                if (i > 0) j.anchor = {-0.3f, 0, 0};
                prev = link;
            }
        }
        {  // a powered ragdoll: trunk, head, two arms, two legs
            doll = limb("pelvis", {0, 2.2f, 4}, kNullEntity, {});
            const Entity chest = limb("chest", {0, 2.9f, 4}, doll, {0, -0.35f, 0});
            limb("head", {0, 3.6f, 4}, chest, {0, -0.35f, 0});
            for (const float side : {-1.0f, 1.0f}) {
                const std::string s = side < 0 ? "l" : "r";
                const Entity upper = limb(s + "_arm", {0.4f * side, 2.9f, 4}, chest, {0, 0.35f, 0});
                limb(s + "_forearm", {0.4f * side, 2.2f, 4}, upper, {0, 0.35f, 0});
                const Entity thigh = limb(s + "_thigh", {0.2f * side, 1.5f, 4}, doll, {0, 0.35f, 0});
                limb(s + "_shin", {0.2f * side, 0.8f, 4}, thigh, {0, 0.35f, 0});
            }
        }
        {  // a slider driven by a motor, with a box riding on it
            const Entity lift = box("lift", {10, 1, -2}, {2, 0.3f, 2}, true);
            Joint3D& j = world.add<Joint3D>(lift);
            j.type = JointType3D::Slider;
            j.axis = {0, 1, 0};
            j.useMotor = true;
            j.motorSpeed = 0.5f;
            j.maxMotorTorque = 500.0f;
            box("rider", {10, 1.7f, -2}, {0.8f, 0.8f, 0.8f}, true);
        }
        {  // a character walking into light boxes, and back
            walker = world.create("walker", "walker");
            world.get<Transform>(walker)->position = {-2, 1.0f, -12};
            world.add<CharacterController3D>(walker).velocity = {1.5f, -2.0f, 0};
            for (int i = 0; i < 3; ++i)
                box("push" + std::to_string(i), {2.0f + 1.1f * float(i), 0.4f, -12}, {0.8f, 0.8f, 0.8f}, true);
        }
        {  // a sensor the character and the pushed boxes pass through
            const Entity zone = box("zone", {1, 1, -12}, {1, 2, 3}, false);
            world.get<Collider3D>(zone)->isTrigger = true;
        }
        {  // destructible ground with a ball on it
            const Entity v = world.create("voxels", "voxels");
            world.get<Transform>(v)->position = {-16, 0, -16};
            VoxelVolume& volume = world.add<VoxelVolume>(v);
            volume.voxelSize = 0.25f;
            volume.collision = true;
            REQUIRE(voxel_volume_create(volume, {24, 4, 24}).ok());
            REQUIRE(voxel_volume_box(volume, {0, 0, 0}, {23, 3, 23}, 1).ok());
            round("voxel_ball", {-13, 4, -13}, 0.5f);
        }
        {  // navigation, with an obstacle that slides across it
            const Entity nav = world.create("nav", "nav");
            NavMesh3D& n = world.add<NavMesh3D>(nav);
            n.size = {16, 4, 12};
            n.cellSize = 0.5f;
            box("wall", {0, 1, 18}, {8, 2, 1}, false);
            world.get<Transform>(nav)->position = {0, 1, 18};
            gate = box("gate", {-6, 1, 15}, {2, 2, 2}, true);
            world.get<RigidBody3D>(gate)->type = BodyType::Kinematic;
            world.get<RigidBody3D>(gate)->velocity = {1.0f, 0, 0};
            world.get<Collider3D>(gate)->navObstacle = true;
        }
        for (int i = 0; i < pile; ++i) {  // two layers in a pen
            const Vec3 at{-6.0f + 0.8f * float(i % 15) + 0.004f * float(i % 7), 0.4f + 0.7f * float(i / 135),
                          -31.0f + 0.8f * float((i / 15) % 9) + 0.004f * float(i % 5)};
            if (i % 3 == 0)
                round("pile" + std::to_string(i), at, 0.35f);
            else
                box("pile" + std::to_string(i), at, {0.6f, 0.6f, 0.6f}, true);
        }
        if (pile > 0) {
            box("pen_w", {-7.5f, 1.5f, -28}, {1, 3, 9}, false);
            box("pen_e", {6.5f, 1.5f, -28}, {1, 3, 9}, false);
            box("pen_n", {0, 1.5f, -33}, {14, 3, 1}, false);
            box("pen_s", {0, 1.5f, -23}, {14, 3, 1}, false);
        }
        {  // a car on the terrain, driving over the bumps
            car = box("car", {18, 1.2f, 20}, {1.8f, 0.5f, 4.0f}, true);
            world.get<RigidBody3D>(car)->mass = 1000.0f;
            const Suspension spring = suspension_setup(1.5f, 0.35f, 0.35f, 0.2f, 0.02f, 250.0f);
            TyreCurve tyre;
            tyre.longitudinal = {{0.1f, 1.0f}, {1.0f, 0.8f}};
            tyre.lateral = {{8.0f, 1.0f}, {30.0f, 0.8f}};
            int i = 0;
            for (const float z : {-1.3f, 1.3f})
                for (const float x : {-0.8f, 0.8f}) {
                    WheelConstraint w;
                    const std::string id = "wheel" + std::to_string(i++);
                    w.wheel = world.create(id, id);
                    w.chassis = car;
                    w.anchor = {x, -0.25f, z};
                    w.restLength = 0.2f;
                    w.radius = 0.35f;
                    w.suspension = spring;
                    w.tyre = tyre;
                    w.driveTorque = z > 0 ? 250.0f : 0.0f;
                    wheels.push_back(w);
                }
            wheels[0].antiRollPartner = wheels[1].wheel;
            wheels[0].antiRollStiffness = 5000.0f;
            wheels[1].antiRollPartner = wheels[0].wheel;
            wheels[1].antiRollStiffness = 5000.0f;
        }
    }

    void tick() {
        // the script: the doll changes its pose and the walker turns round
        if (doll && step % 45 == 30) {
            const float bend = step % 90 == 30 ? 40.0f : -20.0f;
            for (const char* id : {"l_arm", "r_thigh", "r_forearm"})
                world.get<Joint3D>(world.find_by_id(id))->targetRotation = {bend, 0, 0};
        }
        if (walker && step == 260) world.get<CharacterController3D>(walker)->velocity = {-1.5f, -2.0f, 0};
        if (pile > 0 && step % 20 == 0)  // the pile is kept hopping: sleeping bodies are not work for the job threads
            for (int i = 0; i < pile; ++i)
                world.get<RigidBody3D>(world.find_by_id("pile" + std::to_string(i)))->velocity = {0, 1.0f, 0};
        world.events().clear();
        physics.set_wheels(wheels);
        physics.step(world, kDt);
        for (const WheelState& s : physics.wheel_states())
            for (WheelConstraint& w : wheels)
                if (w.wheel == s.wheel) w.angularSpeed = s.angularSpeed;
        events.clear();
        for (const CollisionEvent& e : world.events().collisions)
            events.push_back(std::string(e.phase == CollisionEvent::Phase::Begin ? "begin " : "end ") +
                             world.id_of(e.a) + " " + world.id_of(e.b) + (e.trigger ? " trigger " : " ") +
                             std::to_string(bits(e.impulse)) + " " + std::to_string(bits(e.point.x)) + " " +
                             std::to_string(bits(e.point.y)));
        world.advance_clock(kDt);
        world.flush();
        ++step;
    }

    // One step and what it left behind, the path through the navigation included.
    StepRecord record() {
        tick();
        StepRecord r;
        r.state = PhysicsSnapshotAccess::hash(physics);
        r.events = events;
        const auto path = physics.nav_find_path(world, {-6, 0, 18.0f - 4.0f}, {6, 0, 22});
        REQUIRE(path.ok());
        r.events.push_back("path " + std::to_string(path.value().points.size()) + " " +
                           std::to_string(bits(path.value().length)));
        return r;
    }

    template <class T>
    void save_all(std::vector<std::pair<Entity, T>>& out) {
        out.clear();
        for (const Entity e : world.entities())
            if (const T* c = world.get<T>(e)) out.emplace_back(e, *c);
    }
    template <class T>
    void load_all(const std::vector<std::pair<Entity, T>>& in) {
        for (const auto& [e, value] : in) *world.get<T>(e) = value;
    }
    Saved save() {
        Saved s;
        save_all(s.transforms);
        save_all(s.bodies);
        save_all(s.characters);
        save_all(s.joints);
        save_all(s.navs);
        s.wheels = wheels;
        s.step = step;
        return s;
    }
    void load(const Saved& s) {
        load_all(s.transforms);
        load_all(s.bodies);
        load_all(s.characters);
        load_all(s.joints);
        load_all(s.navs);
        wheels = s.wheels;
        step = s.step;
    }

    bool awake(Entity e) {
        const Json state = physics.debug_state(world);
        for (std::size_t i = 0; i < state.size(); ++i)
            if (state[i].value("entity", std::string()) == world.id_of(e)) return state[i].value("awake", false);
        FAIL("no body for " << world.id_of(e));
        return false;
    }
};

struct Pool {
    explicit Pool(int threads) : started_(threads >= 0) {
        if (started_) REQUIRE(jobs::start(jobs::Settings::threads(threads)));
    }
    ~Pool() {
        if (started_) jobs::stop();
    }
    Pool(const Pool&) = delete;
    Pool& operator=(const Pool&) = delete;
    bool started_;
};

// Whether the step really handed work to the job threads (the pile is what gets it there).
bool jobs_ran() {
    jobs::end_frame();
    return jobs::info().submittedLastFrame > 0;
}

void check_same(const std::vector<StepRecord>& expected, const std::vector<StepRecord>& actual) {
    REQUIRE(actual.size() == expected.size());
    for (std::size_t i = 0; i < expected.size(); ++i) {
        CAPTURE(i);
        REQUIRE(PhysicsSnapshotAccess::first_difference(expected[i].state, actual[i].state) == "");
        REQUIRE(actual[i].events == expected[i].events);
    }
}

// Records the replayed steps with `firstThreads`, goes back and replays them with `secondThreads` (-1: no job system).
void rewind_and_replay(int firstThreads, int secondThreads, int pile, int rounds) {
    Scene s;
    s.pile = pile;
    s.build();
    for (int i = 0; i < kWarmUp; ++i) s.tick();

    // what the scene is meant to be in the middle of
    CHECK_FALSE(s.awake(s.sleeper));
    CHECK_FALSE(s.world.get<Joint3D>(s.rope)->broken);
    const float carAt = s.world.get<Transform>(s.car)->position.z;

    PhysicsImage image;
    PhysicsSnapshotAccess::capture(s.physics, image);
    CHECK_FALSE(image.empty());
    CHECK(image.bytes() > 0);
    const PhysicsStateHash atCapture = PhysicsSnapshotAccess::hash(s.physics);
    const Saved saved = s.save();

    std::vector<StepRecord> first;
    bool woken = false;
    {
        const Pool pool(firstThreads);
        for (int i = 0; i < kReplay; ++i) {
            first.push_back(s.record());
            if (i % 10 == 0) woken = woken || s.awake(s.sleeper);
        }
        if (firstThreads > 0) CHECK(jobs_ran());
    }
    // it all happened
    CHECK(woken);
    CHECK(s.world.get<Joint3D>(s.rope)->broken);
    CHECK(std::fabs(s.world.get<Transform>(s.car)->position.z - carAt) > 3.0f);
    std::size_t contacts = 0, triggers = 0;
    for (const StepRecord& r : first)
        for (const std::string& e : r.events) {
            if (e.find(" trigger ") != std::string::npos)
                ++triggers;
            else if (e.rfind("begin ", 0) == 0)
                ++contacts;
        }
    CHECK(contacts > 20);
    CHECK(triggers > 0);

    for (int round = 0; round < rounds; ++round) {
        CAPTURE(round);
        s.load(saved);
        const Result<void> restored = PhysicsSnapshotAccess::restore(s.physics, s.world, image);
        REQUIRE(restored.ok());
        REQUIRE(PhysicsSnapshotAccess::first_difference(atCapture, PhysicsSnapshotAccess::hash(s.physics)) == "");
        std::vector<StepRecord> again;
        const Pool pool(secondThreads);
        for (int i = 0; i < kReplay; ++i) again.push_back(s.record());
        if (secondThreads > 0) CHECK(jobs_ran());
        check_same(first, again);
    }
}

}  // namespace

// (two rounds: the second goes back over a physics that has already been restored once)
TEST_CASE("snapshot physics3d: a restored world steps the same for 300 steps") { rewind_and_replay(-1, -1, 0, 2); }

TEST_CASE("snapshot physics3d: steps recorded without threads replay the same on them") {
    rewind_and_replay(-1, 3, kPileSize, 1);
}

TEST_CASE("snapshot physics3d: once warm, capture and restore allocate nothing and memory stays level") {
    Scene s;
    s.build();
    for (int i = 0; i < kWarmUp; ++i) s.tick();
    PhysicsImage image;
    PhysicsSnapshotAccess::capture(s.physics, image);
    const Saved saved = s.save();
    std::size_t level = 0, inCapture = 0, inRestore = 0;
    for (int round = 0; round < 1000; ++round) {
        for (int i = 0; i < 4; ++i) s.tick();
        s.load(saved);
        std::size_t before = fa_test_allocations();
        REQUIRE(PhysicsSnapshotAccess::restore(s.physics, s.world, image).ok());
        const std::size_t restored = fa_test_allocations() - before;
        before = fa_test_allocations();
        PhysicsSnapshotAccess::capture(s.physics, image);
        if (round >= 10) {
            inRestore += restored;
            inCapture += fa_test_allocations() - before;
        }
        if (round == 299) level = fa_test_live_blocks();  // (every buffer, the World's too, has met its size by now)
        if (round > 299 && round % 100 == 99) {
            CAPTURE(round);
            CHECK(fa_test_live_blocks() == level);
        }
    }
    std::printf("[alloc] snapshot 3d: %zu allocations in 990 restores, %zu in 990 captures\n", inRestore, inCapture);
#if defined(_LIBCPP_VERSION)
    CHECK(inRestore == 0);
    CHECK(inCapture == 0);
#elif defined(__GLIBCXX__)
    // (libstdc++ takes a new bucket array when a hash map's copy has another bucket count than the map it goes into)
    CHECK(inRestore <= 2 * 990);
    CHECK(inCapture <= 2 * 990);
#endif  // MSVC's containers allocate on their own (test_physics3d_alloc.cpp): printed, not compared
}

TEST_CASE("snapshot physics3d: terrain raised, a body gone and one made since the capture are undone") {
    Scene s;
    s.build();
    const Entity spare = s.world.create("spare", "spare");
    s.world.get<Transform>(spare)->position = {-20, 6, -20};
    for (int i = 0; i < kWarmUp; ++i) s.tick();
    PhysicsImage image;
    PhysicsSnapshotAccess::capture(s.physics, image);
    const PhysicsStateHash atCapture = PhysicsSnapshotAccess::hash(s.physics);
    const Saved saved = s.save();
    const Entity terrain = s.world.find_by_id("terrain");
    const Heightfield3D flat = *s.world.get<Heightfield3D>(terrain);
    std::vector<StepRecord> first;
    for (int i = 0; i < kReplay; ++i) first.push_back(s.record());

    s.load(saved);
    REQUIRE(PhysicsSnapshotAccess::restore(s.physics, s.world, image).ok());
    // another future: other ground under everything, a crate less, a ball more
    Heightfield3D& h = *s.world.get<Heightfield3D>(terrain);
    const std::vector<float> raised(49 * 49, 0.4f);
    h.heights.assign(raised.data(), raised.size());
    const Entity gone = s.world.find_by_id("crate");
    const Collider3D shape = *s.world.get<Collider3D>(gone);
    s.world.remove<Collider3D>(gone);
    s.world.remove<RigidBody3D>(gone);
    s.world.add<Collider3D>(spare).shape = ColliderShape3D::Sphere;
    s.world.add<RigidBody3D>(spare);
    for (int i = 0; i < 40; ++i) s.tick();
    CHECK(PhysicsSnapshotAccess::first_difference(first[39].state, PhysicsSnapshotAccess::hash(s.physics)) != "");
    const auto down = [&](Vec3 from) {
        const auto hit = s.physics.raycast3d(s.world, from, {0, -1, 0}, 20.0f);
        return hit ? hit->point.y : -100.0f;
    };
    CHECK(down({30, 10, -40}) == doctest::Approx(0.4f));

    s.world.remove<Collider3D>(spare);
    s.world.remove<RigidBody3D>(spare);
    s.world.add<Collider3D>(gone) = shape;
    s.world.add<RigidBody3D>(gone);
    *s.world.get<Heightfield3D>(terrain) = flat;
    s.world.flush();
    s.load(saved);
    REQUIRE(PhysicsSnapshotAccess::restore(s.physics, s.world, image).ok());
    REQUIRE(PhysicsSnapshotAccess::first_difference(atCapture, PhysicsSnapshotAccess::hash(s.physics)) == "");
    std::vector<StepRecord> again;
    for (int i = 0; i < kReplay; ++i) again.push_back(s.record());
    check_same(first, again);
}

TEST_CASE("snapshot physics3d: ground dug since the capture is whole again") {
    Scene s;
    s.build();
    for (int i = 0; i < kWarmUp; ++i) s.tick();
    const Entity e = s.world.find_by_id("voxels");
    const ArrayU8 cells = s.world.get<VoxelVolume>(e)->voxels;
    PhysicsImage image;
    PhysicsSnapshotAccess::capture(s.physics, image);
    const PhysicsStateHash atCapture = PhysicsSnapshotAccess::hash(s.physics);
    const Saved saved = s.save();
    const auto top = [&] {
        const auto hit = s.physics.raycast3d(s.world, {-14.5f, 10, -14.5f}, {0, -1, 0}, 15.0f);
        return hit ? hit->point.y : -100.0f;
    };
    const float whole = top();
    CHECK(whole > 0.5f);
    REQUIRE(voxel_volume_box(*s.world.get<VoxelVolume>(e), {0, 1, 0}, {23, 3, 23}, 0).ok());
    for (int i = 0; i < 40; ++i) s.tick();
    CHECK(top() < whole - 0.5f);

    s.world.get<VoxelVolume>(e)->voxels = cells;
    s.load(saved);
    REQUIRE(PhysicsSnapshotAccess::restore(s.physics, s.world, image).ok());
    CHECK(PhysicsSnapshotAccess::first_difference(atCapture, PhysicsSnapshotAccess::hash(s.physics)) == "");
    for (int i = 0; i < 40; ++i) s.tick();
    CHECK(top() == doctest::Approx(whole));
}

TEST_CASE("snapshot physics3d: with the World's snapshot, dug terrain and voxels step the same and rebuild nothing") {
    Scene s;
    World& w = s.world;
    const Entity ground = w.create("ground", "ground");
    Terrain3D& t = w.add<Terrain3D>(ground);
    t.size = {32, 32};
    t.heightScale = 10.0f;
    w.terrain().adopt(ground, "", TerrainHeights::flat(33, 20000));
    const Entity blocks = w.create("blocks", "blocks");
    w.get<Transform>(blocks)->position = {0, 6, 0};
    VoxelVolume& v = w.add<VoxelVolume>(blocks);
    v.voxelSize = 0.25f;
    v.collision = true;
    REQUIRE(voxel_volume_create(v, {40, 4, 24}).ok());
    REQUIRE(voxel_volume_box(v, {0, 0, 0}, {39, 3, 23}, 1).ok());
    s.box("on_voxels", {0, 8, 0}, {1, 1, 1}, true);
    s.box("on_terrain", {10, 5, 10}, {1, 1, 1}, true);
    s.round("rolling", {-10, 5, -10}, 0.5f);
    w.get<RigidBody3D>(w.find_by_id("rolling"))->velocity = {1, 0, 0};
    const auto step = [&] {
        StepRecord r;
        s.tick();
        r.state = PhysicsSnapshotAccess::hash(s.physics);
        r.events = s.events;
        return r;
    };
    const auto dig = [&](int c, std::uint8_t id) {
        auto h = w.terrain().heights(w, ground);
        for (int r = 0; r < 33; ++r) h->set(c, r, 15000);
        h->mark_dirty({c, 0, c, 32});
        REQUIRE(voxel_volume_box(*w.get<VoxelVolume>(blocks), {c, 1, 0}, {c + 6, 3, 23}, id).ok());
    };
    for (int i = 0; i < 90; ++i) step();
    dig(20, 0);  // an edit the physics takes in the first step after the capture
    WorldSnapshot world;
    PhysicsImage image;
    capture(w, world);
    PhysicsSnapshotAccess::capture(s.physics, image);
    const int clock = s.step;
    const PhysicsStateHash atCapture = PhysicsSnapshotAccess::hash(s.physics);
    std::vector<StepRecord> first;
    for (int i = 0; i < 80; ++i) {
        if (i == 30) dig(5, 0);
        first.push_back(step());
    }
    for (int round = 0; round < 3; ++round) {
        INFO("round ", round);
        REQUIRE(restore(world, w).ok());
        REQUIRE(PhysicsSnapshotAccess::restore(s.physics, w, image).ok());
        s.step = clock;
        REQUIRE(PhysicsSnapshotAccess::first_difference(atCapture, PhysicsSnapshotAccess::hash(s.physics)) == "");
        if (round == 1) {  // another future in between: other holes with the same number of edits
            for (int i = 0; i < 40; ++i) {
                if (i == 10) dig(26, 0);
                step();
            }
            continue;
        }
        std::vector<StepRecord> again;
        for (int i = 0; i < 80; ++i) {
            if (i == 30) dig(5, 0);
            again.push_back(step());
        }
        check_same(first, again);
    }
}
