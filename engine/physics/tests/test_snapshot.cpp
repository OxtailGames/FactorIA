// The snapshot prototype of the 2D physics: a Box2D world (and Physics2D around it) captured in memory, restored in
// place, and then stepping bit for bit as it did the first time.
#include <doctest.h>

#include <algorithm>
#include <cmath>
#include <cstdint>
#include <cstring>
#include <vector>

#include "../src/b2_image.h"
#include "box2d/box2d.h"

using namespace fa;
using fa::detail::B2WorldImage;

namespace {

constexpr float kStep = 1.0f / 60.0f;

struct Fnv {
    std::uint64_t h = 1469598103934665603ull;
    void bytes(const void* p, std::size_t n) {
        const auto* b = static_cast<const unsigned char*>(p);
        for (std::size_t i = 0; i < n; ++i) h = (h ^ b[i]) * 1099511628211ull;
    }
    void u(std::uint64_t v) { bytes(&v, sizeof v); }
    void f(float v) { bytes(&v, sizeof v); }
    void v(b2Vec2 x) {
        f(x.x);
        f(x.y);
    }
    void shape(b2ShapeId s) { u(std::uint64_t(std::uint32_t(s.index1)) | (std::uint64_t(s.generation) << 32)); }
};

// What a game would keep outside Box2D: the ids of what it made. Copied and put back with the world.
struct Scene {
    std::vector<b2BodyId> bodies;
    std::vector<b2JointId> joints;
    std::vector<b2ShapeId> sensors;
    std::vector<b2ChainId> chains;
    b2BodyId ground{}, character{}, platform{}, mouseTarget{};
    int step = 0;
    int seenBegin = 0, seenSensor = 0, seenHit = 0, seenEnd = 0, mostAsleep = 0;
};

b2BodyId add_box(b2WorldId w, Scene& s, float x, float y, float hx, float hy, b2BodyType type = b2_dynamicBody) {
    b2BodyDef bd = b2DefaultBodyDef();
    bd.type = type;
    bd.position = {x, y};
    const b2BodyId b = b2CreateBody(w, &bd);
    b2ShapeDef sd = b2DefaultShapeDef();
    sd.enableContactEvents = true;
    sd.enableSensorEvents = true;
    sd.enableHitEvents = true;
    const b2Polygon p = b2MakeBox(hx, hy);
    b2CreatePolygonShape(b, &sd, &p);
    s.bodies.push_back(b);
    return b;
}

b2ShapeId add_sensor(b2BodyId body, Scene& s, b2Vec2 at, float radius) {
    b2ShapeDef sd = b2DefaultShapeDef();
    sd.isSensor = true;
    sd.enableSensorEvents = true;
    const b2Circle c{at, radius};
    const b2ShapeId id = b2CreateCircleShape(body, &sd, &c);
    s.sensors.push_back(id);
    return id;
}

b2ChainId add_chain(b2BodyId body, Scene& s, float x0, float y, int points) {
    std::vector<b2Vec2> pts;
    // Right to left: a chain's solid side is on the right of its direction, so this one holds what falls on it.
    for (int i = points - 1; i >= 0; --i)
        pts.push_back({x0 + float(i) * 1.5f, y + ((i % 3 == 0) ? 0.4f : 0.0f) - float(i % 2) * 0.15f});
    b2ChainDef cd = b2DefaultChainDef();
    cd.points = pts.data();
    cd.count = int(pts.size());
    cd.enableSensorEvents = true;
    const b2ChainId id = b2CreateChain(body, &cd);
    s.chains.push_back(id);
    return id;
}

// Stacks, every joint kind, sensors, chains, a moving platform and a character.
b2WorldId build(Scene& s, int columns = 8, int rows = 7) {
    b2WorldDef wd = b2DefaultWorldDef();
    wd.gravity = {0, -10};
    wd.hitEventThreshold = 0.5f;
    const b2WorldId w = b2CreateWorld(&wd);

    b2BodyDef gd = b2DefaultBodyDef();
    s.ground = b2CreateBody(w, &gd);
    add_chain(s.ground, s, -30, 0, 40);
    add_chain(s.ground, s, -30, -4, 12);
    b2ShapeDef floorDef = b2DefaultShapeDef();
    const b2Segment floor{{-60, -8}, {60, -8}};
    b2CreateSegmentShape(s.ground, &floorDef, &floor);
    add_sensor(s.ground, s, {-20, 2}, 2.5f);
    add_sensor(s.ground, s, {4, 1}, 1.5f);

    for (int c = 0; c < columns; ++c)
        for (int r = 0; r < rows; ++r)
            add_box(w, s, -24.0f + float(c) * 2.0f + float(r % 2) * 0.05f, 1.0f + float(r) * 1.02f, 0.5f, 0.5f);

    // a bridge of revolute joints, a weld, a distance spring, a slider and a wheel
    b2BodyId prev = s.ground;
    for (int i = 0; i < 8; ++i) {
        const b2BodyId link = add_box(w, s, 8.0f + float(i), 6.0f, 0.45f, 0.12f);
        b2RevoluteJointDef jd = b2DefaultRevoluteJointDef();
        jd.bodyIdA = prev;
        jd.bodyIdB = link;
        const b2Vec2 pivot{7.5f + float(i), 6.0f};
        jd.localAnchorA = b2Body_GetLocalPoint(prev, pivot);
        jd.localAnchorB = b2Body_GetLocalPoint(link, pivot);
        jd.enableLimit = i > 0;
        jd.lowerAngle = -0.8f;
        jd.upperAngle = 0.8f;
        s.joints.push_back(b2CreateRevoluteJoint(w, &jd));
        prev = link;
    }
    add_box(w, s, 11, 9, 0.6f, 0.6f);
    add_box(w, s, 13, 10, 0.4f, 0.4f);
    const b2BodyId wa = add_box(w, s, 18, 3, 0.5f, 0.5f), wb = add_box(w, s, 19, 3, 0.5f, 0.5f);
    b2WeldJointDef weld = b2DefaultWeldJointDef();
    weld.bodyIdA = wa;
    weld.bodyIdB = wb;
    weld.localAnchorA = {0.5f, 0};
    weld.localAnchorB = {-0.5f, 0};
    weld.angularHertz = 4.0f;
    s.joints.push_back(b2CreateWeldJoint(w, &weld));
    const b2BodyId weight = add_box(w, s, 22, 7, 0.4f, 0.4f);
    b2DistanceJointDef dj = b2DefaultDistanceJointDef();
    dj.bodyIdA = s.ground;
    dj.bodyIdB = weight;
    dj.localAnchorA = {22, 10};
    dj.length = 2.5f;
    dj.enableSpring = true;
    dj.hertz = 1.5f;
    dj.dampingRatio = 0.1f;
    s.joints.push_back(b2CreateDistanceJoint(w, &dj));
    const b2BodyId slider = add_box(w, s, 25, 4, 0.5f, 0.3f);
    b2PrismaticJointDef pj = b2DefaultPrismaticJointDef();
    pj.bodyIdA = s.ground;
    pj.bodyIdB = slider;
    pj.localAnchorA = {25, 4};
    pj.localAxisA = {0, 1};
    pj.enableLimit = true;
    pj.lowerTranslation = -2;
    pj.upperTranslation = 2;
    pj.enableMotor = true;
    pj.motorSpeed = 1.5f;
    pj.maxMotorForce = 40;
    s.joints.push_back(b2CreatePrismaticJoint(w, &pj));
    const b2BodyId wheel = add_box(w, s, 27, 2, 0.3f, 0.3f);
    b2WheelJointDef wj = b2DefaultWheelJointDef();
    wj.bodyIdA = slider;
    wj.bodyIdB = wheel;
    wj.localAnchorA = {2, -2};
    wj.enableMotor = true;
    wj.motorSpeed = 3;
    wj.maxMotorTorque = 5;
    s.joints.push_back(b2CreateWheelJoint(w, &wj));
    s.mouseTarget = add_box(w, s, -4, 5, 0.3f, 0.3f);
    b2MouseJointDef mj = b2DefaultMouseJointDef();
    mj.bodyIdA = s.ground;
    mj.bodyIdB = s.mouseTarget;
    mj.target = {-4, 5};
    mj.maxForce = 100;
    s.joints.push_back(b2CreateMouseJoint(w, &mj));
    b2MotorJointDef mo = b2DefaultMotorJointDef();
    const b2BodyId hover = add_box(w, s, -8, 8, 0.3f, 0.3f);
    mo.bodyIdA = s.ground;
    mo.bodyIdB = hover;
    mo.linearOffset = {-8, 8};
    mo.maxForce = 60;
    mo.maxTorque = 5;
    s.joints.push_back(b2CreateMotorJoint(w, &mo));

    s.platform = add_box(w, s, -2, 2, 2.0f, 0.2f, b2_kinematicBody);
    add_sensor(s.platform, s, {0, 1}, 0.8f);

    b2BodyDef cd = b2DefaultBodyDef();
    cd.type = b2_dynamicBody;
    cd.position = {-2, 4};
    cd.fixedRotation = true;
    s.character = b2CreateBody(w, &cd);
    b2ShapeDef csd = b2DefaultShapeDef();
    csd.enableContactEvents = true;
    csd.enableSensorEvents = true;
    csd.enableHitEvents = true;
    const b2Capsule cap{{0, -0.4f}, {0, 0.4f}, 0.35f};
    b2CreateCapsuleShape(s.character, &csd, &cap);
    s.bodies.push_back(s.character);
    return w;
}

// The game's logic of one step: it depends only on the step number and the world's state.
void play(b2WorldId w, Scene& s) {
    const int n = s.step++;
    const b2Vec2 v = b2Body_GetLinearVelocity(s.character);
    const b2Vec2 p = b2Body_GetPosition(s.character);
    const b2RayResult floor = b2World_CastRayClosest(w, p, {0, -1.0f}, b2DefaultQueryFilter());
    const float walk = ((n / 90) % 2 == 0) ? -4.0f : 4.0f;
    b2Body_SetLinearVelocity(s.character, {walk, (floor.hit && n % 45 == 0) ? 7.0f : v.y});
    b2Body_SetAwake(s.character, true);
    b2Body_SetLinearVelocity(s.platform, {(n / 120) % 2 == 0 ? 1.5f : -1.5f, 0});

    // Structural changes, all of them after the capture point of the tests (step 100).
    if (n == 130) {
        b2DestroyBody(s.bodies[3]);  // inside a stack that sleeps
        b2DestroyBody(s.bodies[10]);
        b2DestroyJoint(s.joints[3]);  // the bridge breaks
    }
    if (n == 150) {
        for (int i = 0; i < 40; ++i) add_box(w, s, -22.0f + float(i % 10) * 1.3f, 12.0f + float(i / 10), 0.3f, 0.3f);
        add_sensor(s.ground, s, {-10, 3}, 2.0f);
    }
    if (n == 170) {
        b2DestroyChain(s.chains[1]);
        add_chain(s.ground, s, -10, -3, 25);
    }
    if (n == 190) {
        b2DestroyShape(s.sensors[0], true);
        b2Body_Disable(s.bodies[20]);
    }
    if (n == 210) b2Body_Enable(s.bodies[20]);
    if (n == 230) b2Body_ApplyLinearImpulseToCenter(s.bodies[15], {6, 3}, true);  // wakes a sleeping island
    if (n == 250) {
        b2Body_SetType(s.bodies[25], b2_kinematicBody);
        b2MouseJoint_SetTarget(s.joints[s.joints.size() - 2], {2, 7});
    }
    if (n == 280)
        for (int i = 0; i < 6; ++i) b2DestroyBody(s.bodies[30 + i]);

    b2World_Step(w, kStep, 4);
}

// Every body, contact (with its impulses), joint force and event of the step just taken.
std::uint64_t state_hash(b2WorldId w, Scene& s) {
    Fnv h;
    std::vector<b2ContactData> contacts;
    int asleep = 0;
    for (const b2BodyId b : s.bodies) {
        const bool valid = b2Body_IsValid(b);
        h.u(valid);
        if (!valid) continue;
        const b2Transform t = b2Body_GetTransform(b);
        h.v(t.p);
        h.f(t.q.c);
        h.f(t.q.s);
        h.v(b2Body_GetLinearVelocity(b));
        h.f(b2Body_GetAngularVelocity(b));
        const bool awake = b2Body_IsAwake(b);
        h.u(awake);
        asleep += !awake;
        contacts.resize(std::size_t(b2Body_GetContactCapacity(b)));
        const int n = b2Body_GetContactData(b, contacts.data(), int(contacts.size()));
        h.u(std::uint64_t(n));
        for (int i = 0; i < n; ++i) {
            const b2ContactData& c = contacts[std::size_t(i)];
            h.shape(c.shapeIdA);
            h.shape(c.shapeIdB);
            for (int k = 0; k < c.manifold.pointCount; ++k) {
                h.v(c.manifold.points[k].point);
                h.f(c.manifold.points[k].separation);
                h.f(c.manifold.points[k].normalImpulse);
                h.f(c.manifold.points[k].tangentImpulse);
                h.u(c.manifold.points[k].id);
            }
        }
    }
    s.mostAsleep = std::max(s.mostAsleep, asleep);
    for (const b2JointId j : s.joints) {
        const bool valid = b2Joint_IsValid(j);
        h.u(valid);
        if (!valid) continue;
        h.v(b2Joint_GetConstraintForce(j));
        h.f(b2Joint_GetConstraintTorque(j));
    }
    const b2ContactEvents ce = b2World_GetContactEvents(w);
    for (int i = 0; i < ce.beginCount; ++i) {
        h.shape(ce.beginEvents[i].shapeIdA);
        h.shape(ce.beginEvents[i].shapeIdB);
        h.v(ce.beginEvents[i].manifold.normal);
    }
    h.u(0xb);
    for (int i = 0; i < ce.endCount; ++i) {
        h.shape(ce.endEvents[i].shapeIdA);
        h.shape(ce.endEvents[i].shapeIdB);
    }
    h.u(0xe);
    for (int i = 0; i < ce.hitCount; ++i) {
        h.shape(ce.hitEvents[i].shapeIdA);
        h.shape(ce.hitEvents[i].shapeIdB);
        h.v(ce.hitEvents[i].point);
        h.f(ce.hitEvents[i].approachSpeed);
    }
    const b2SensorEvents se = b2World_GetSensorEvents(w);
    for (int i = 0; i < se.beginCount; ++i) {
        h.shape(se.beginEvents[i].sensorShapeId);
        h.shape(se.beginEvents[i].visitorShapeId);
    }
    h.u(0x5);
    for (int i = 0; i < se.endCount; ++i) {
        h.shape(se.endEvents[i].sensorShapeId);
        h.shape(se.endEvents[i].visitorShapeId);
    }
    const b2BodyEvents be = b2World_GetBodyEvents(w);
    h.u(std::uint64_t(be.moveCount));
    for (int i = 0; i < be.moveCount; ++i) {
        h.v(be.moveEvents[i].transform.p);
        h.u(be.moveEvents[i].fellAsleep);
    }
    const b2Counters k = b2World_GetCounters(w);
    for (const int c : {k.bodyCount, k.shapeCount, k.contactCount, k.jointCount, k.islandCount, k.treeHeight,
                        k.staticTreeHeight})
        h.u(std::uint64_t(c));
    for (const int c : k.colorCounts) h.u(std::uint64_t(c));
    s.seenBegin += ce.beginCount;
    s.seenEnd += ce.endCount;
    s.seenHit += ce.hitCount;
    s.seenSensor += se.beginCount + se.endCount;
    return h.h;
}

std::vector<std::uint64_t> run(b2WorldId w, Scene& s, int steps) {
    std::vector<std::uint64_t> out;
    for (int i = 0; i < steps; ++i) {
        play(w, s);
        out.push_back(state_hash(w, s));
    }
    return out;
}

// The first index where two runs differ, -1 when they are the same.
int first_difference(const std::vector<std::uint64_t>& a, const std::vector<std::uint64_t>& b) {
    if (a.size() != b.size()) return 0;
    for (std::size_t i = 0; i < a.size(); ++i)
        if (a[i] != b[i]) return int(i);
    return -1;
}

}  // namespace

TEST_CASE("snapshot box2d: this is the Box2D the image was written for") {
    // src/b2_image.cpp lists the buffers of b2World by hand: review it (world.h, solver_set.h, broad_phase.h,
    // constraint_graph.h) before moving this number.
    const b2Version v = b2GetVersion();
    CHECK(v.major == 3);
    CHECK(v.minor == 1);
    CHECK(v.revision == 1);
}

TEST_CASE("snapshot box2d: a restored world steps bit for bit, contacts, joints and events included") {
    Scene s;
    const b2WorldId w = build(s);
    run(w, s, 100);
    CHECK(s.mostAsleep > 0);

    const Scene atCapture = s;
    B2WorldImage image;
    fa::detail::b2_image_capture(w, image);
    REQUIRE(!image.bytes.empty());

    const std::vector<std::uint64_t> first = run(w, s, 300);
    CHECK(s.seenBegin > 100);
    CHECK(s.seenEnd > 10);
    CHECK(s.seenHit > 10);
    CHECK(s.seenSensor > 5);
    CHECK(s.mostAsleep > 10);
    CHECK(first.front() != first.back());

    for (int time = 0; time < 2; ++time) {
        CAPTURE(time);
        s = atCapture;
        REQUIRE(fa::detail::b2_image_restore(w, image));
        CHECK(first_difference(first, run(w, s, 300)) == -1);
    }

    // From a world that has less than the image (nearly everything destroyed, buffers of sleeping sets gone).
    for (const b2BodyId b : s.bodies)
        if (b2Body_IsValid(b)) b2DestroyBody(b);
    for (int i = 0; i < 5; ++i) b2World_Step(w, kStep, 4);
    s = atCapture;
    REQUIRE(fa::detail::b2_image_restore(w, image));
    CHECK(first_difference(first, run(w, s, 300)) == -1);

    // A capture right after a restore, and one in the middle of the replay, are as good as the first.
    s = atCapture;
    REQUIRE(fa::detail::b2_image_restore(w, image));
    B2WorldImage again;
    fa::detail::b2_image_capture(w, again);
    run(w, s, 137);
    const Scene middle = s;
    B2WorldImage mid;
    fa::detail::b2_image_capture(w, mid);
    const std::vector<std::uint64_t> tail = run(w, s, 163);
    s = middle;
    REQUIRE(fa::detail::b2_image_restore(w, mid));
    CHECK(first_difference(tail, run(w, s, 163)) == -1);
    s = atCapture;
    REQUIRE(fa::detail::b2_image_restore(w, again));
    CHECK(first_difference(first, run(w, s, 300)) == -1);

    // The hash sees a difference this small.
    s = atCapture;
    REQUIRE(fa::detail::b2_image_restore(w, image));
    b2Body_ApplyLinearImpulseToCenter(s.bodies[0], {0.001f, 0}, true);
    CHECK(first_difference(first, run(w, s, 300)) >= 0);
    b2DestroyWorld(w);
}

TEST_CASE("snapshot box2d: other worlds are untouched, and a destroyed world is rebuilt in its slot") {
    Scene s, other;
    const b2WorldId w = build(s);
    const b2WorldId o = build(other, 5, 8);
    run(w, s, 100);
    run(o, other, 100);
    const Scene atCapture = s, otherAtCapture = other;
    B2WorldImage image, otherImage;
    fa::detail::b2_image_capture(w, image);
    fa::detail::b2_image_capture(o, otherImage);
    const std::vector<std::uint64_t> first = run(w, s, 200);
    const std::vector<std::uint64_t> otherFirst = run(o, other, 200);

    // Restoring one while the other carries on.
    other = otherAtCapture;
    REQUIRE(fa::detail::b2_image_restore(o, otherImage));
    std::vector<std::uint64_t> a, b;
    s = atCapture;
    REQUIRE(fa::detail::b2_image_restore(w, image));
    for (int i = 0; i < 200; ++i) {
        a.push_back(run(w, s, 1)[0]);
        b.push_back(run(o, other, 1)[0]);
        if (i == 50) {
            const Scene keep = s;
            B2WorldImage here;
            fa::detail::b2_image_capture(w, here);
            REQUIRE(fa::detail::b2_image_restore(w, here));
            s = keep;
        }
    }
    CHECK(first_difference(first, a) == -1);
    CHECK(first_difference(otherFirst, b) == -1);

    // The world is destroyed and another made in the same slot (a scene change): the image goes into it.
    b2DestroyWorld(w);
    b2WorldDef wd = b2DefaultWorldDef();
    const b2WorldId fresh = b2CreateWorld(&wd);
    REQUIRE(fresh.index1 == w.index1);
    s = atCapture;
    REQUIRE(fa::detail::b2_image_restore(fresh, image));
    CHECK(first_difference(first, run(w, s, 200)) == -1);  // the old id is the world's again
    b2DestroyWorld(w);
    b2DestroyWorld(o);
    CHECK_FALSE(fa::detail::b2_image_restore(w, image));
}
