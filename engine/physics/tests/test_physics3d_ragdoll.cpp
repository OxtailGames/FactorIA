// What a ragdoll needs from the 3D solver: a group whose bodies do not collide with each other, chain drag that can be
// turned off, velocities for the bodies on bones (BoneAttachment) and a parented body whose rotation does not drift.
#include <doctest.h>

#include <algorithm>
#include <cmath>
#include <cstring>
#include <format>
#include <string>
#include <vector>

#include "fa/core/fs.h"
#include "fa/core/jobs.h"
#include "fa/physics/physics.h"
#include "fa/scene/animation.h"
#include "fa/scene/bone_attachment.h"
#include "fa/scene/components.h"
#include "fa/scene/serialize.h"
#include "fa/scene/world.h"
#include "fa_test_paths.h"

using namespace fa;

namespace {

constexpr float kDt = 1.0f / 60.0f;

struct Sim {
    World world;
    Physics physics;
    std::vector<CollisionEvent> events;
    Sim() {
        ensure_builtin_components();
        physics.init(PhysicsSettings{});
    }
    void run(int steps) {
        for (int i = 0; i < steps; ++i) {
            world.events().clear();
            physics.step(world, kDt);
            for (const CollisionEvent& e : world.events().collisions) events.push_back(e);
            world.advance_clock(kDt);
            world.flush();
        }
    }
};

Entity add_box(World& w, const std::string& id, Vec3 pos, Vec3 size, bool dynamic) {
    Entity e = w.create(id, id);
    w.get<Transform>(e)->position = pos;
    w.add<Collider3D>(e).size = size;
    if (dynamic) w.add<RigidBody3D>(e);
    return e;
}

Entity add_ball(World& w, const std::string& id, Vec3 pos, float radius) {
    Entity e = w.create(id, id);
    w.get<Transform>(e)->position = pos;
    Collider3D& c = w.add<Collider3D>(e);
    c.shape = ColliderShape3D::Sphere;
    c.radius = radius;
    w.add<RigidBody3D>(e).gravityScale = 0.0f;
    return e;
}

Vec3 pos_of(World& w, Entity e) { return w.world_position(e); }
Vec3 vel_of(World& w, Entity e) { return w.get<RigidBody3D>(e)->velocity; }

// A skinned character (bones Root and Tip at y = 1; clip Bend turns Tip 0 -> 90 degrees about Z in 1 s) with a sphere
// hitbox 1 m above the Tip, stepped in the engine's order.
struct Hero {
    std::filesystem::path oldRoot = fs::project_root();
    Sim sim;
    Entity hero, hand;
    explicit Hero(BodyType type = BodyType::Dynamic, float radius = 0.1f) {
        fs::set_project_root(FA_REPO_ROOT);
        World& w = sim.world;
        hero = w.create("hero", "hero");
        w.add<MeshRenderer>(hero).mesh = "engine/render/tests/data/skinned_two_bone.gltf";
        w.add<Animator>(hero).loop = false;
        hand = w.create("hand", "hand");
        w.set_parent(hand, hero, false);
        BoneAttachment& a = w.add<BoneAttachment>(hand);
        a.bone = "Tip";
        a.offset = {0.0f, 1.0f, 0.0f};
        Collider3D& c = w.add<Collider3D>(hand);
        c.shape = ColliderShape3D::Sphere;
        c.radius = radius;
        w.add<RigidBody3D>(hand).type = type;
    }
    ~Hero() { fs::set_project_root(oldRoot); }
    World& world() { return sim.world; }
    void step(float dt = kDt) {
        World& w = sim.world;
        prepare_bone_attachments(w);
        sim.physics.sync(w);
        prepare_bone_attachments(w);
        w.events().clear();
        sim.physics.step(w, dt);
        for (const CollisionEvent& e : w.events().collisions) sim.events.push_back(e);
        update_animators(w, dt);
        update_bone_attachments(w);
        w.flush();
    }
    void steps(int n) {
        for (int i = 0; i < n; ++i) step();
    }
    void bend() { REQUIRE(animator_play(sim.world, hero, "Bend", 0.0f).ok()); }
    Vec3 velocity() { return vel_of(sim.world, hand); }
    Vec3 spin() { return sim.world.get<RigidBody3D>(hand)->angularVelocity; }
    // Lets go of the hitbox where it is: its Transform takes the pose, then the attachment is switched off.
    void release() {
        World& w = sim.world;
        w.set_world_position(hand, w.world_position(hand));
        w.get<BoneAttachment>(hand)->enabled = false;
    }
};

float rotation_between(const Mat4& a, const Mat4& b) {  // degrees between two rotations with unit columns
    float trace = 0.0f;
    for (int c = 0; c < 3; ++c)
        trace += a.m[c * 4] * b.m[c * 4] + a.m[c * 4 + 1] * b.m[c * 4 + 1] + a.m[c * 4 + 2] * b.m[c * 4 + 2];
    return degrees(std::acos(std::clamp((trace - 1.0f) * 0.5f, -1.0f, 1.0f)));
}

}  // namespace

TEST_CASE("3d ragdoll: colliders of one noCollideGroup pass through each other and nothing else does") {
    Sim s;
    add_box(s.world, "floor", {0, -0.5f, 0}, {20, 1, 20}, false);
    const Entity a = add_box(s.world, "a", {0, 0.5f, 0}, {1, 1, 1}, true);
    const Entity b = add_box(s.world, "b", {0.4f, 0.5f, 0}, {1, 1, 1}, true);
    s.world.get<Collider3D>(a)->noCollideGroup = "doll";
    s.world.get<Collider3D>(b)->noCollideGroup = "doll";
    s.run(60);
    CHECK(pos_of(s.world, a).x == doctest::Approx(0.0f).epsilon(0.01));
    CHECK(pos_of(s.world, b).x == doctest::Approx(0.4f).epsilon(0.01));
    CHECK(pos_of(s.world, a).y == doctest::Approx(0.5f).epsilon(0.02));  // the floor still holds them
    for (const CollisionEvent& e : s.events) CHECK((s.world.id_of(e.a) == "floor" || s.world.id_of(e.b) == "floor"));

    // Queries still see both.
    const auto hits = s.physics.raycast3d_all(s.world, {-5, 0.5f, 0}, {1, 0, 0}, 20.0f);
    CHECK(hits.size() == 2);
    CHECK(s.physics.overlap_sphere3d(s.world, {0.2f, 0.5f, 0}, 0.1f).size() == 2);

    // Another group collides: the two are pushed apart, although they were at rest.
    s.world.get<Collider3D>(b)->noCollideGroup = "other";
    s.run(60);
    CHECK(pos_of(s.world, b).x - pos_of(s.world, a).x > 0.9f);
}

TEST_CASE("3d ragdoll: chainDrag 0 lets a chain of three fall at full speed") {
    auto fall = [](float drag) {
        Sim s;
        std::vector<Entity> links;
        for (int i = 0; i < 3; ++i) {
            const Entity e = add_box(s.world, std::format("link{}", i), {float(i), 100, 0}, {0.8f, 0.2f, 0.2f}, true);
            s.world.get<RigidBody3D>(e)->chainDrag = drag;
            if (i > 0) {
                Joint3D& j = s.world.add<Joint3D>(e);
                j.connected = links.back();
                j.anchor = {-0.5f, 0, 0};
            }
            links.push_back(e);
        }
        s.run(120);
        return vel_of(s.world, links[1]).y;
    };
    CHECK(fall(0.0f) == doctest::Approx(-9.81f * 2.0f).epsilon(0.01));
    const float dragged = fall(1.0f);  // the default: v = g / drag * (1 - e^(-drag * t))
    CHECK(dragged < -7.5f);
    CHECK(dragged > -9.0f);
    Sim s;
    CHECK(s.world.add<RigidBody3D>(s.world.create("x", "x")).chainDrag == 1.0f);
}

TEST_CASE("3d ragdoll: a body on a bone has the velocity of its bone") {
    Hero h;
    h.bend();
    h.step();
    CHECK(length(h.velocity()) == 0.0f);  // no pose before this one
    h.steps(20);
    // The point 1 m above the Tip turns at 90 degrees per second about +Z: 1.571 m/s along the circle.
    CHECK(length(h.velocity()) == doctest::Approx(1.5708f).epsilon(0.01));
    CHECK(h.velocity().x < -1.0f);
    CHECK(h.spin().z == doctest::Approx(90.0f).epsilon(0.01));
    CHECK(std::fabs(h.spin().x) < 0.1f);
    // It stays on its bone: the velocity does not carry it away.
    const float a = radians(90.0f * 20.0f * kDt);  // the pose the last step saw
    CHECK(length(pos_of(h.world(), h.hand) - Vec3{-std::sin(a), 1.0f + std::cos(a), 0}) < 0.05f);
    // The clip ends and holds: no speed.
    h.steps(60);
    CHECK(length(h.velocity()) < 1e-4f);
    CHECK(length(h.spin()) < 1e-2f);
}

TEST_CASE("3d ragdoll: a released body keeps the bone's velocity, a kinematic one stops") {
    for (const BodyType type : {BodyType::Dynamic, BodyType::Kinematic}) {
        CAPTURE(int(type));
        Hero h(type);
        h.world().get<RigidBody3D>(h.hand)->gravityScale = 0.0f;
        h.bend();
        h.steps(20);
        h.release();
        h.step();
        const Vec3 v = h.velocity(), at = pos_of(h.world(), h.hand);
        h.steps(10);
        if (type == BodyType::Dynamic) {
            CHECK(length(v) == doctest::Approx(1.5708f).epsilon(0.01));
            CHECK(length(h.velocity() - v) < 1e-3f);
            CHECK(length(pos_of(h.world(), h.hand) - (at + v * (10 * kDt))) < 1e-3f);
            CHECK(h.spin().z == doctest::Approx(90.0f).epsilon(0.02));
        } else {
            CHECK(length(v) == 0.0f);
            CHECK(length(pos_of(h.world(), h.hand) - at) < 1e-5f);
        }
    }
}

TEST_CASE("3d ragdoll: a teleport, a cut to another clip and an origin shift are not velocities") {
    SUBCASE("moving the character is") {
        Hero h;
        h.steps(3);
        for (int i = 0; i < 5; ++i) {
            h.world().get<Transform>(h.hero)->position.x += 0.1f;
            h.step();
        }
        CHECK(h.velocity().x == doctest::Approx(6.0f).epsilon(0.01));
    }
    SUBCASE("entity.teleport() marks a move as a jump") {
        Hero h;
        h.steps(3);
        h.world().get<Transform>(h.hero)->position.x += 0.5f;
        h.world().interp_teleport(h.hero);
        h.step();
        CHECK(length(h.velocity()) == 0.0f);
        CHECK(pos_of(h.world(), h.hand).x == doctest::Approx(0.5f));
    }
    SUBCASE("a jump too fast to be a move") {
        Hero h;
        h.steps(3);
        h.world().get<Transform>(h.hero)->position.x += 5.0f;
        h.step();
        CHECK(length(h.velocity()) == 0.0f);
    }
    SUBCASE("a turn too fast to be a move") {
        Hero h;
        h.world().get<BoneAttachment>(h.hand)->offset = {0, -1, 0};  // on the pivot: only its turn changes
        h.steps(3);
        h.world().get<Transform>(h.hero)->rotation.y += 170.0f;
        h.step();
        CHECK(length(h.spin()) == 0.0f);
    }
    SUBCASE("an animator stopped or switched with no fade") {
        for (const bool stop : {true, false}) {
            CAPTURE(stop);
            Hero h;
            h.bend();
            h.steps(31);  // about 45 degrees: the jump back is under the speed limit, so only the cut can tell
            const Vec3 before = pos_of(h.world(), h.hand);
            if (stop)
                REQUIRE(animator_stop(h.world(), h.hero).ok());
            else
                REQUIRE(animator_play(h.world(), h.hero, "Spline", 0.0f).ok());
            float fastest = 0.0f;
            for (int i = 0; i < 3; ++i) {
                h.step();
                fastest = std::max(fastest, length(h.velocity()));
            }
            CHECK(length(pos_of(h.world(), h.hand) - before) > 0.1f);  // it did jump
            CHECK(fastest < 5.0f);
        }
    }
    SUBCASE("a floating origin shift") {
        Hero h;
        h.bend();
        h.steps(20);
        h.world().rebase({256, 0, 0});
        h.sim.physics.origin_shifted(h.world(), {256, 0, 0});
        h.step();
        CHECK(length(h.velocity()) == doctest::Approx(1.5708f).epsilon(0.02));
    }
    SUBCASE("what moved during a pause is not") {
        Hero h;
        h.bend();
        h.steps(10);
        h.step(0.0f);
        h.world().get<Transform>(h.hero)->position.x += 0.2f;  // 12 m/s if it counted
        h.step(0.0f);
        h.step();
        CHECK(length(h.velocity()) == 0.0f);
        h.step();
        CHECK(length(h.velocity()) == doctest::Approx(1.5708f).epsilon(0.02));
    }
    SUBCASE("the time scale back at 1 does not multiply what a follower moved") {
        Hero h;
        h.steps(3);
        for (int i = 0; i < 5; ++i) {
            h.world().get<Transform>(h.hero)->position.x += 6.0f * 0.2f * kDt;
            h.step(0.2f * kDt);
        }
        CHECK(h.velocity().x == doctest::Approx(6.0f).epsilon(0.01));
        h.world().get<Transform>(h.hero)->position.x += 6.0f * kDt;  // moved for this step, before it
        h.step();
        CHECK(h.velocity().x == doctest::Approx(6.0f).epsilon(0.01));
    }
    SUBCASE("a long seek of the animator is not, a time moved by hand every step is") {
        Hero h;
        h.bend();
        h.steps(31);
        Animator& a = *h.world().get<Animator>(h.hero);
        const std::uint32_t cuts = a.rt.cuts;
        a.time = 0.05f;  // back about 40 degrees: under the speed limit, so only the cut can tell
        const Vec3 before = pos_of(h.world(), h.hand);
        float fastest = 0.0f;
        for (int i = 0; i < 3; ++i) {
            h.step();
            fastest = std::max(fastest, length(h.velocity()));
            a.playing = false;
        }
        CHECK(length(pos_of(h.world(), h.hand) - before) > 0.5f);
        CHECK(fastest < 5.0f);
        CHECK(a.rt.cuts == cuts + 1);
        for (int i = 0; i < 20; ++i) {
            a.time += kDt;
            h.step();
        }
        CHECK(length(h.velocity()) == doctest::Approx(1.5708f).epsilon(0.01));
        CHECK(a.rt.cuts == cuts + 1);
        // Round a loop it is the shorter way that counts.
        a.loop = true;
        a.time = 0.98f;
        h.step();
        const std::uint32_t atTheEnd = a.rt.cuts;
        a.time = 0.03f;
        h.step();
        CHECK(a.rt.cuts == atTheEnd);
    }
    SUBCASE("a steady move above the limit is a move") {
        Hero h;
        h.steps(3);
        for (int i = 0; i < 4; ++i) {
            h.world().get<Transform>(h.hero)->position.x += 100.0f * kDt;
            h.step();
            if (i == 0) CHECK(length(h.velocity()) == 0.0f);  // the first step of it cannot be told from a jump
        }
        CHECK(h.velocity().x == doctest::Approx(100.0f).epsilon(0.01));
    }
    SUBCASE("a jump of 20 m is zero for its step only") {
        Hero h;
        h.steps(3);
        h.world().get<Transform>(h.hero)->position.x += 20.0f;
        h.step();
        CHECK(length(h.velocity()) == 0.0f);
        h.world().get<Transform>(h.hero)->position.x += 0.1f;
        h.step();
        CHECK(h.velocity().x == doctest::Approx(6.0f).epsilon(0.01));
    }
}

TEST_CASE("3d ragdoll: a character on a swinging hitbox is carried but its view is not turned") {
    Hero h(BodyType::Kinematic);
    World& w = h.world();
    w.get<BoneAttachment>(h.hand)->offset = {0, -1, 0};  // on the pivot: the box turns where it is
    Collider3D& c = *w.get<Collider3D>(h.hand);
    c.shape = ColliderShape3D::Box;
    c.size = {4.0f, 0.4f, 4.0f};
    const Entity walker = w.create("walker", "walker");
    w.get<Transform>(walker)->position = {1.0f, 1.15f, 0};
    w.add<CharacterController3D>(walker);
    float vy = 0.0f;
    auto frame = [&](float turn) {
        auto r = h.sim.physics.move_character(w, walker, {0, vy * kDt, 0});
        REQUIRE(r.has_value());
        vy = r->isGrounded ? -0.5f : vy - 9.81f * kDt;
        w.get<Transform>(h.hero)->rotation.y += turn;
        h.step();
    };
    for (int i = 0; i < 40; ++i) frame(0.0f);
    for (int i = 0; i < 30; ++i) frame(1.5f);  // 45 degrees in half a second
    CHECK(std::fabs(pos_of(w, walker).z) > 0.5f);
    CHECK(w.get<Transform>(walker)->rotation.y == 0.0f);
}

TEST_CASE("3d ragdoll: a fast body on a bone pushes what it passes through within one step") {
    Hero h;
    const Entity ball = add_ball(h.world(), "ball", {1.75f, 2.0f, 0}, 0.1f);
    h.steps(3);
    for (int i = 0; i < 6; ++i) {  // 30 m/s: the hand is at x = 1.5, then at 2.0: never drawn on the ball
        h.world().get<Transform>(h.hero)->position.x += 0.5f;
        h.step();
    }
    CHECK(vel_of(h.world(), ball).x > 20.0f);
    CHECK(pos_of(h.world(), ball).x > pos_of(h.world(), h.hand).x);
}

TEST_CASE("3d ragdoll: a dynamic body with a turned parent spins like one without for 10000 steps") {
    Sim s;
    s.world.settings().gravity3D = {0, 0, 0};
    const Entity parent = s.world.create("parent", "parent");
    s.world.get<Transform>(parent)->rotation = {37, 20, -15};
    const Entity child = s.world.create("child", "child"), free = s.world.create("free", "free");
    s.world.set_parent(child, parent, false);
    s.world.set_world_position(child, {10, 0, 0});
    s.world.get<Transform>(free)->position = {-10, 0, 0};
    for (const Entity e : {child, free}) {
        s.world.add<Collider3D>(e);  // a cube: no axis is unstable, so two equal spins stay equal
        s.world.add<RigidBody3D>(e);
    }
    // Both start with the same world rotation.
    s.world.get<Transform>(free)->rotation = s.world.get<Transform>(parent)->rotation;
    for (const Entity e : {child, free}) s.world.get<RigidBody3D>(e)->angularVelocity = {200, 90, 45};
    float worst = 0.0f;
    for (int i = 0; i < 100; ++i) {
        s.run(100);
        worst = std::max(worst, rotation_between(s.world.world_matrix(child), s.world.world_matrix(free)));
    }
    MESSAGE("worst angle between the two: " << worst << " deg");
    CHECK(worst < 0.1f);

    // The parent turns: the child's orientation follows it.
    const Mat4 before = s.world.world_matrix(child);
    s.world.get<RigidBody3D>(child)->angularVelocity = {0, 0, 0};
    s.run(1);
    const Mat4 still = s.world.world_matrix(child);
    s.world.get<Transform>(parent)->rotation.y += 90.0f;
    s.run(1);
    CHECK(rotation_between(s.world.world_matrix(child), still) > 45.0f);
    CHECK(rotation_between(before, still) < 5.0f);
}

namespace {

struct Pool {
    explicit Pool(int threads) {
        const jobs::Settings s = threads < 0 ? jobs::Settings::inline_jobs() : jobs::Settings::threads(threads);
        REQUIRE(jobs::start(s));
    }
    ~Pool() { jobs::stop(); }
};

// 150 three-link chains with their own group and no chain drag, falling in a heap while a character swings a hitbox
// through it, and the positions they end at.
std::vector<Vec3> drop_dolls(int threads) {
    Pool pool(threads);
    Hero h(BodyType::Kinematic, 0.5f);
    Sim& s = h.sim;
    s.world.get<Transform>(h.hero)->position = {-1.5f, 0, 2.5f};
    add_box(s.world, "floor", {0, -0.5f, 0}, {60, 1, 60}, false);
    std::vector<Entity> all;
    for (int d = 0; d < 150; ++d) {
        Entity last;
        for (int i = 0; i < 3; ++i) {
            const Entity e =
                add_box(s.world, std::format("d{}_{}", d, i),
                        {float(d % 6) * 0.9f, 0.3f + float(d / 36) * 0.5f, float(d / 6 % 6) + float(i) * 0.4f},
                        {0.2f, 0.2f, 0.5f}, true);
            s.world.get<RigidBody3D>(e)->chainDrag = 0.0f;
            s.world.get<Collider3D>(e)->noCollideGroup = std::format("doll{}", d);
            if (i > 0) {
                Joint3D& j = s.world.add<Joint3D>(e);
                j.connected = last;
                j.anchor = {0, 0, -0.2f};
            }
            last = e;
            all.push_back(e);
        }
    }
    h.bend();
    for (int i = 0; i < 60; ++i) {
        s.world.get<Transform>(h.hero)->position.x += 0.08f;
        h.step();
    }
    CHECK(std::any_of(s.events.begin(), s.events.end(),
                      [&](const CollisionEvent& e) { return e.a == h.hand || e.b == h.hand; }));
    std::vector<Vec3> out;
    for (const Entity e : all) out.push_back(pos_of(s.world, e));
    return out;
}

// Twenty chains of five links of every joint type, most with a motor at work, hung from one static post or one moving
// kinematic bar (which the chains of a kind share) over a floor. Each chain is a group of its own that the job threads
// solve apart. Every link's world matrix after two seconds.
std::vector<Mat4> drop_motor_chains(int threads) {
    Pool pool(threads);
    Sim s;
    add_box(s.world, "floor", {10, -0.5f, 0}, {60, 1, 20}, false);
    const Entity post = add_box(s.world, "post", {10, 6, -2}, {22, 0.2f, 0.2f}, false);
    const Entity bar = add_box(s.world, "bar", {10, 4, 2}, {22, 0.2f, 0.2f}, true);
    s.world.get<RigidBody3D>(bar)->type = BodyType::Kinematic;
    s.world.get<RigidBody3D>(bar)->velocity = {0.2f, 0, 0};
    const JointType3D types[] = {JointType3D::Ball, JointType3D::Hinge, JointType3D::Fixed, JointType3D::SixDof,
                                 JointType3D::Distance};
    std::vector<Entity> all;
    for (int c = 0; c < 20; ++c) {
        const bool still = c % 2 == 0;
        Entity last = still ? post : bar;
        for (int i = 0; i < 5; ++i) {
            const Entity e = add_box(s.world, std::format("c{}_{}", c, i),
                                     {float(c), still ? 6.0f : 4.0f, (still ? -1.7f : 2.3f) + float(i) * 0.45f},
                                     {0.2f, 0.2f, 0.4f}, true);
            s.world.get<Collider3D>(e)->noCollideGroup = std::format("chain{}", c);
            if (i == 2) s.world.get<RigidBody3D>(e)->centerOfMass = {0.05f, -0.03f, 0.1f};  // off its middle
            Joint3D& j = s.world.add<Joint3D>(e);
            j.type = types[std::size_t(c + i) % std::size(types)];
            j.connected = last;
            j.anchor = {0, 0, -0.22f};
            j.axis = {1, 0, 0};
            if (j.type == JointType3D::Hinge) {
                j.useLimits = true;
                j.useMotor = true;
                j.motorSpeed = c % 4 < 2 ? 60.0f : -60.0f;
            } else if (j.type == JointType3D::Ball) {
                j.swingLimit = 40.0f;
                j.twistLowerLimit = -20.0f;
                j.twistUpperLimit = 20.0f;
                j.useMotor = true;
                j.motorHertz = 4.0f;
                j.targetRotation = {15, 0, 0};
                j.maxMotorTorque = 50.0f;
            } else if (j.type == JointType3D::Distance) {
                j.length = 0.1f;
            }
            last = e;
            all.push_back(e);
        }
    }
    s.run(120);
    std::vector<Mat4> out;
    for (const Entity e : all) {
        out.push_back(s.world.world_matrix(e));
        const JointType3D type = s.world.get<Joint3D>(e)->type;
        if (type == JointType3D::SixDof || type == JointType3D::Distance) continue;
        const auto frame = s.physics.joint_frame3d(s.world, e);
        REQUIRE(frame.has_value());
        CHECK(length(frame->anchor - frame->connectedAnchor) < 0.02f);
    }
    return out;
}

}  // namespace

TEST_CASE("3d ragdoll: motor chains on shared anchors are the same inline and with 0, 1 and 3 job threads") {
    const std::vector<Mat4> inline_ = drop_motor_chains(-1);
    for (const int threads : {0, 1, 3}) {
        CAPTURE(threads);
        const std::vector<Mat4> got = drop_motor_chains(threads);
        REQUIRE(got.size() == inline_.size());
        CHECK(std::memcmp(got.data(), inline_.data(), got.size() * sizeof(Mat4)) == 0);
    }
}

TEST_CASE("3d ragdoll: a heap of grouped chains is the same inline and with 1 and 8 job threads") {
    const std::vector<Vec3> inline_ = drop_dolls(-1);
    for (const int threads : {1, 8}) {
        CAPTURE(threads);
        const std::vector<Vec3> got = drop_dolls(threads);
        REQUIRE(got.size() == inline_.size());
        CHECK(std::memcmp(got.data(), inline_.data(), got.size() * sizeof(Vec3)) == 0);
    }
}
