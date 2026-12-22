// SoftBody2D (fa/scene/soft_body2d.h): the deformable bodies of the 2D physics, engine/physics/src/soft2d.cpp.
#include <doctest.h>

#include <algorithm>
#include <cmath>
#include <cstdio>
#include <limits>
#include <span>
#include <string>
#include <vector>

#include "fa/physics/physics.h"
#include "fa/scene/serialize.h"
#include "fa/scene/soft_body2d.h"
#include "fa/scene/state_hash.h"
#include "fa/scene/tilemap.h"

using namespace fa;

namespace {

constexpr float kDt = 1.0f / 60.0f;
constexpr float kGround = -180.0f;  // the top of add_ground

struct Sim {
    World world;
    Physics physics;
    std::vector<CollisionEvent> events;
    Sim() { physics.init(PhysicsSettings{}); }
    void run(int steps, float dt = kDt) {
        for (int i = 0; i < steps; ++i) {
            world.events().clear();
            physics.step(world, dt);
            for (const CollisionEvent& e : world.events().collisions) events.push_back(e);
            world.advance_clock(dt);
            world.flush();
        }
    }
    int count(CollisionEvent::Phase phase, bool trigger, Entity a, Entity b) const {
        int n = 0;
        for (const CollisionEvent& e : events)
            if (e.phase == phase && e.trigger == trigger && ((e.a == a && e.b == b) || (e.a == b && e.b == a))) ++n;
        return n;
    }
    bool awake(Entity e) const {
        const std::string& id = world.id_of(e);
        for (const Json& j : physics.debug_state(world))
            if (j["entity"] == id) return j["awake"].get<bool>();
        FAIL("no debug state for " << id);
        return false;
    }
};

Entity add_box(World& w, const char* id, Vec2 pos, Vec2 size, BodyType type, bool withBody = true) {
    Entity e = w.create(id, id);
    w.get<Transform>(e)->position = {pos.x, pos.y, 0};
    w.add<Collider2D>(e).size = size;
    if (withBody) w.add<RigidBody2D>(e).type = type;
    return e;
}

Entity add_ground(World& w, float topY = kGround) {
    return add_box(w, "ground", {0, topY - 20}, {2000, 40}, BodyType::Static, false);
}

Entity add_soft(World& w, const std::string& id, Vec2 pos, float radius = 32.0f,
                SoftBody2DPreset preset = SoftBody2DPreset::Jelly, int count = 24) {
    Entity e = w.create(id, id);
    w.get<Transform>(e)->position = {pos.x, pos.y, 0};
    SoftBody2D& s = w.add<SoftBody2D>(e);
    s.preset = preset;
    s.radius = radius;
    s.pointCount = count;
    return e;
}

const std::vector<Vec2>& points(const Sim& s, Entity e) { return s.world.get<SoftBody2D>(e)->rt.points; }
float area_ratio(const Sim& s, Entity e) {
    const SoftBody2DRuntime& rt = s.world.get<SoftBody2D>(e)->rt;
    return soft_body2d_area(rt.points) / soft_body2d_area(rt.rest);
}
Vec2 lowest(const Sim& s, Entity e) {
    Vec2 lo{1e9f, 1e9f};
    for (const Vec2& p : points(s, e)) lo = {std::min(lo.x, p.x), std::min(lo.y, p.y)};
    return lo;
}
Vec2 highest(const Sim& s, Entity e) {
    Vec2 hi{-1e9f, -1e9f};
    for (const Vec2& p : points(s, e)) hi = {std::max(hi.x, p.x), std::max(hi.y, p.y)};
    return hi;
}
Vec3 pos_of(const Sim& s, Entity e) { return s.world.world_position(e); }

bool all_finite(const Sim& s, Entity e) {
    for (const Vec2& p : points(s, e))
        if (!std::isfinite(p.x) || !std::isfinite(p.y)) return false;
    return true;
}

// How far the deepest point of `a` lies inside the outline of `b` (0 = not at all).
float overlap_depth(const Sim& s, Entity a, Entity b) {
    const std::vector<Vec2>& poly = points(s, b);
    float deepest = 0.0f;
    for (const Vec2& p : points(s, a)) {
        bool in = false;
        float best = 1e9f;
        for (std::size_t i = 0, j = poly.size() - 1; i < poly.size(); j = i++) {
            const Vec2 u = poly[i], v = poly[j];
            if ((u.y > p.y) != (v.y > p.y) && p.x < (v.x - u.x) * (p.y - u.y) / (v.y - u.y) + u.x) in = !in;
            const Vec2 d = v - u;
            const float t = std::clamp(((p.x - u.x) * d.x + (p.y - u.y) * d.y) / (d.x * d.x + d.y * d.y), 0.0f, 1.0f);
            best = std::min(best, length(p - (u + d * t)));
        }
        if (in) deepest = std::max(deepest, best);
    }
    return deepest;
}

// The largest distance between a point of the body and its place in the undented rest shape, turned with the body.
float deformation(const Sim& s, Entity e) {
    const SoftBody2DRuntime& rt = s.world.get<SoftBody2D>(e)->rt;
    const float c = std::cos(rt.angle), n = std::sin(rt.angle);
    float worst = 0.0f;
    for (std::size_t i = 0; i < rt.points.size(); ++i) {
        const Vec2 q = rt.rest[i];
        const Vec2 goal = rt.center + Vec2{q.x * c - q.y * n, q.x * n + q.y * c};
        worst = std::max(worst, length(rt.points[i] - goal));
    }
    return worst;
}

// How far the deepest point of the body lies inside the box collider of `box` (0 = not at all).
float inside_box(const Sim& s, Entity soft, Entity box) {
    const Vec3 at = pos_of(s, box);
    const Vec2 half = s.world.get<Collider2D>(box)->size * 0.5f;
    const float turn = radians(s.world.get<Transform>(box)->rotation.z);
    const float c = std::cos(turn), n = std::sin(turn);
    float deepest = 0.0f;
    for (const Vec2& p : points(s, soft)) {
        const float x = (p.x - at.x) * c + (p.y - at.y) * n, y = -(p.x - at.x) * n + (p.y - at.y) * c;
        deepest = std::max(deepest, std::min(half.x - std::fabs(x), half.y - std::fabs(y)));
    }
    return deepest;
}

// Linear momentum and kinetic energy of a soft body and a box collider body (default ppm, world units).
struct Motion {
    float px = 0.0f, py = 0.0f, energy = 0.0f;
};
Motion motion(const Sim& s, Entity soft, Entity box) {
    Motion m;
    const SoftBody2D& sb = *s.world.get<SoftBody2D>(soft);
    const float density = sb.density > 0.0f ? sb.density : 1.0f;
    const float point = density * soft_body2d_area(sb.rt.rest) / 10000.0f / static_cast<float>(sb.rt.points.size());
    for (const Vec2& v : sb.rt.velocities) {
        m.px += point * v.x;
        m.py += point * v.y;
        m.energy += 0.5f * point * (v.x * v.x + v.y * v.y);
    }
    const RigidBody2D& rb = *s.world.get<RigidBody2D>(box);
    const Collider2D& col = *s.world.get<Collider2D>(box);
    const float mass = col.density * col.size.x * col.size.y / 10000.0f;
    const float inertia = mass * (col.size.x * col.size.x + col.size.y * col.size.y) / 12.0f;
    const float spin = radians(rb.angularVelocity);
    m.px += mass * rb.velocity.x;
    m.py += mass * rb.velocity.y;
    m.energy +=
        0.5f * mass * (rb.velocity.x * rb.velocity.x + rb.velocity.y * rb.velocity.y) + 0.5f * inertia * spin * spin;
    return m;
}

// The body's points relative to its centre.
std::vector<Vec2> shape_of(const Sim& s, Entity e) {
    const SoftBody2DRuntime& rt = s.world.get<SoftBody2D>(e)->rt;
    std::vector<Vec2> out;
    for (const Vec2& p : rt.points) out.push_back(p - rt.center);
    return out;
}

// The largest distance from a point of `a`, mirrored by (sx, sy), to the nearest point of `b`.
float shape_gap(const std::vector<Vec2>& a, const std::vector<Vec2>& b, float sx = 1.0f, float sy = 1.0f) {
    float worst = a.size() == b.size() ? 0.0f : 1e9f;
    for (const Vec2& p : a) {
        float best = 1e9f;
        for (const Vec2& q : b) best = std::min(best, length(Vec2{p.x * sx, p.y * sy} - q));
        worst = std::max(worst, best);
    }
    return worst;
}

Entity add_triangle(World& w, const char* id, Vec2 pos) {
    Entity e = add_soft(w, id, pos);
    SoftBody2D& s = *w.get<SoftBody2D>(e);
    s.shape = SoftBody2DShape::Polygon;
    s.points = {-30, -20, 50, -20, -30, 40};
    s.fixedRotation = true;
    s.allowSleep = false;
    return e;
}

}  // namespace

TEST_CASE("soft2d: a soft circle rests on a static box without sinking into it") {
    Sim s;
    Entity ground = add_ground(s.world);
    Entity jelly = add_soft(s.world, "jelly", {0, 0});
    s.run(240);
    CHECK(lowest(s, jelly).y > kGround - 1.5f);
    CHECK(lowest(s, jelly).y < kGround + 2.0f);
    CHECK(pos_of(s, jelly).y > kGround + 12.0f);
    CHECK(pos_of(s, jelly).y < kGround + 33.0f);
    CHECK(std::fabs(pos_of(s, jelly).x) < 6.0f);
    CHECK(length(s.world.get<SoftBody2D>(jelly)->velocity) < 8.0f);
    CHECK(s.physics.is_grounded(s.world, jelly));
    CHECK(s.physics.is_grounded2d(s.world, jelly));
    CHECK_FALSE(s.physics.is_touching2d(s.world, jelly, {1, 0}));
    // It may bounce while it lands: every contact that ended had begun, and one is still there.
    CHECK(s.count(CollisionEvent::Phase::Begin, false, jelly, ground) ==
          s.count(CollisionEvent::Phase::End, false, jelly, ground) + 1);
    for (const CollisionEvent& e : s.events) {
        if (e.phase != CollisionEvent::Phase::Begin) continue;
        CHECK(e.a == jelly);
        CHECK(e.normal.y < -0.9f);  // from a to b
        CHECK(e.impulse > 100.0f);  // the speed it landed with
        CHECK(e.point.y == doctest::Approx(kGround).epsilon(0.03));
    }
    s.events.clear();
    s.run(120);
    CHECK(s.events.empty());  // at rest: one contact that stays
}

TEST_CASE("soft2d: every ready shape and a hand-written outline fall and come to rest") {
    Sim s;
    add_ground(s.world);
    Entity box = add_soft(s.world, "box", {-200, 0});
    s.world.get<SoftBody2D>(box)->shape = SoftBody2DShape::Box;
    s.world.get<SoftBody2D>(box)->size = {64, 48};
    Entity capsule = add_soft(s.world, "capsule", {0, 0});
    s.world.get<SoftBody2D>(capsule)->shape = SoftBody2DShape::Capsule;
    s.world.get<SoftBody2D>(capsule)->size = {40, 80};
    Entity poly = add_soft(s.world, "poly", {200, 0});
    SoftBody2D& p = *s.world.get<SoftBody2D>(poly);
    p.shape = SoftBody2DShape::Polygon;
    p.points = {-40, -20, -40, 20, 0, 30, 40, 20, 40, -20};  // written clockwise
    s.run(240);
    for (const Entity e : {box, capsule, poly}) {
        CHECK(all_finite(s, e));
        CHECK(soft_body2d_area(points(s, e)) > 0.0f);
        CHECK(lowest(s, e).y > kGround - 1.5f);
        CHECK(lowest(s, e).y < kGround + 2.0f);
        CHECK(area_ratio(s, e) > 0.75f);
        CHECK(area_ratio(s, e) < 1.15f);
    }
    CHECK(points(s, box).size() == 24);
    CHECK(points(s, poly).size() == 5);
}

TEST_CASE("soft2d: it slides over the tiles of two tilemaps without snagging at the seam") {
    Sim s;
    auto floor = [&](const char* id, float x) {
        Entity map = s.world.create(id, id);
        s.world.get<Transform>(map)->position = {x, kGround, 0};
        Tilemap& tm = s.world.add<Tilemap>(map);
        tm.tileSize = {32, 32};
        tm.solidTiles = Json::array({1});
        set_tilemap_grid(tm, 10, 2, std::vector<int>(20, 1));
    };
    floor("left", -320.0f);
    floor("right", 0.0f);
    Entity jelly = add_soft(s.world, "jelly", {-200, kGround + 34});
    s.world.get<SoftBody2D>(jelly)->friction = 0.0f;
    s.run(60);
    CHECK(s.physics.is_grounded(s.world, jelly));
    s.world.get<SoftBody2D>(jelly)->velocity = {240, 0};
    float top = -1e9f, bottom = 1e9f;
    for (int i = 0; i < 90; ++i) {
        s.run(1);
        top = std::max(top, lowest(s, jelly).y);
        bottom = std::min(bottom, lowest(s, jelly).y);
    }
    CHECK(pos_of(s, jelly).x > 80.0f);  // across the seam at x = 0
    CHECK(s.world.get<SoftBody2D>(jelly)->velocity.x > 180.0f);
    CHECK(bottom > kGround - 2.0f);
    CHECK(top < kGround + 4.0f);  // it never hopped
}

TEST_CASE("soft2d: it pushes a rigid box and the box deforms it") {
    Sim s;
    add_ground(s.world);
    Entity jelly = add_soft(s.world, "jelly", {-120, kGround + 33});
    Entity box = add_box(s.world, "box", {0, kGround + 16}, {32, 32}, BodyType::Dynamic);
    s.run(60);
    const float boxX = pos_of(s, box).x;
    s.world.get<SoftBody2D>(jelly)->velocity = {500, 0};
    float squashed = 0.0f, slowest = 0.0f, fastest = 0.0f, inside = 0.0f, back = 0.0f;
    for (int i = 0; i < 60; ++i) {
        s.run(1);
        squashed = std::max(squashed, deformation(s, jelly));
        slowest = std::min(slowest, s.world.get<RigidBody2D>(box)->velocity.x);
        fastest = std::max(fastest, s.world.get<RigidBody2D>(box)->velocity.x);
        back = std::min(back, s.world.get<SoftBody2D>(jelly)->velocity.x);
        inside = std::max(inside, inside_box(s, jelly, box));
    }
    CHECK(slowest > -20.0f);
    CHECK(fastest > 50.0f);
    CHECK(fastest < 1000.0f);  // no more than a bounce off a body moving at 500
    CHECK(back > -250.0f);
    CHECK(inside < 6.0f);
    CHECK(pos_of(s, box).x > boxX + 20.0f);
    CHECK(squashed > 4.0f);
    CHECK(s.count(CollisionEvent::Phase::Begin, false, jelly, box) >= 1);
    CHECK(inside_box(s, jelly, box) < 2.0f);
    CHECK(pos_of(s, jelly).x < pos_of(s, box).x);
}

TEST_CASE("soft2d: a rigid circle and a kinematic body push it") {
    Sim s;
    add_ground(s.world);
    Entity jelly = add_soft(s.world, "jelly", {0, kGround + 33});
    Entity ball = s.world.create("ball", "ball");
    s.world.get<Transform>(ball)->position = {-150, kGround + 16, 0};
    s.world.add<Collider2D>(ball).shape = ColliderShape::Circle;
    s.world.get<Collider2D>(ball)->size = {32, 32};
    s.world.add<RigidBody2D>(ball);
    s.world.get<RigidBody2D>(ball)->velocity = {500, 0};
    float slowest = 0.0f, fastest = 0.0f;
    for (int i = 0; i < 90; ++i) {
        s.run(1);
        slowest = std::min(slowest, s.world.get<RigidBody2D>(ball)->velocity.x);
        fastest = std::max(fastest, s.world.get<SoftBody2D>(jelly)->velocity.x);
    }
    CHECK(pos_of(s, jelly).x > 10.0f);
    CHECK(slowest > -250.0f);
    CHECK(fastest > 50.0f);
    CHECK(fastest < 750.0f);

    Sim k;
    add_ground(k.world);
    Entity soft = add_soft(k.world, "jelly", {0, kGround + 33});
    Entity pusher = add_box(k.world, "pusher", {-120, kGround + 26}, {32, 48}, BodyType::Kinematic);
    k.run(60);
    k.world.get<RigidBody2D>(pusher)->velocity = {100, 0};
    for (int i = 0; i < 120; ++i) {
        k.run(1);
        CHECK(std::fabs(k.world.get<SoftBody2D>(soft)->velocity.x) < 300.0f);
    }
    k.world.get<RigidBody2D>(pusher)->velocity = {0, 0};
    CHECK(pos_of(k, pusher).x == doctest::Approx(80.0f).epsilon(0.05));
    CHECK(pos_of(k, soft).x > 100.0f);
    CHECK(all_finite(k, soft));
    CHECK(area_ratio(k, soft) > 0.7f);
}

TEST_CASE("soft2d: a heavy crate on a light jelly stays stable") {
    Sim s;
    add_ground(s.world);
    Entity jelly = add_soft(s.world, "jelly", {0, kGround + 33}, 32);  // about 0.3 kg
    s.run(30);
    Entity crate = add_box(s.world, "crate", {0, kGround + 110}, {64, 64}, BodyType::Dynamic);
    s.world.get<Collider2D>(crate)->density = 10.0f;  // about 4 kg
    s.run(420);
    CHECK(all_finite(s, jelly));
    CHECK(area_ratio(s, jelly) > 0.2f);
    CHECK(soft_body2d_area(points(s, jelly)) > 0.0f);
    CHECK(lowest(s, jelly).y > kGround - 3.0f);
    CHECK(pos_of(s, crate).y > kGround + 31.0f);  // never through the ground
    CHECK(length(s.world.get<RigidBody2D>(crate)->velocity) < 30.0f);
    CHECK(s.physics.is_grounded(s.world, crate));
}

TEST_CASE("soft2d: a pile of five soft bodies does not interpenetrate") {
    Sim s;
    add_ground(s.world);
    add_box(s.world, "wallL", {-70, kGround + 200}, {20, 400}, BodyType::Static, false);
    add_box(s.world, "wallR", {70, kGround + 200}, {20, 400}, BodyType::Static, false);
    std::vector<Entity> pile;
    for (int i = 0; i < 5; ++i)
        pile.push_back(
            add_soft(s.world, "j" + std::to_string(i), {i % 2 ? 8.0f : -8.0f, kGround + 40 + 80.0f * i}, 30));
    s.run(480);
    float worst = 0.0f;
    for (const Entity a : pile) {
        CHECK(all_finite(s, a));
        CHECK(area_ratio(s, a) > 0.6f);
        CHECK(lowest(s, a).y > kGround - 3.0f);
        CHECK(lowest(s, a).x > -63.0f);
        CHECK(highest(s, a).x < 63.0f);
        for (const Entity b : pile)
            if (a != b) worst = std::max(worst, overlap_depth(s, a, b));
    }
    CHECK(worst < 4.0f);
    CHECK(s.count(CollisionEvent::Phase::Begin, false, pile[0], pile[1]) >= 1);
    s.run(600);
    for (const Entity a : pile) CHECK_FALSE(s.awake(a));  // a pile at rest does not keep itself awake
}

TEST_CASE("soft2d: a fast body does not pass through a thin wall or floor") {
    Sim s;
    s.world.settings().gravity2D = {0, 0};
    add_box(s.world, "wall", {200, 0}, {10, 400}, BodyType::Static, false);
    add_box(s.world, "floor", {-400, -200}, {200, 10}, BodyType::Static, false);
    Entity a = add_soft(s.world, "a", {0, 0});
    Entity b = add_soft(s.world, "b", {-400, 0}, 16, SoftBody2DPreset::Tyre, 12);
    s.run(1);
    s.world.get<SoftBody2D>(a)->velocity = {3000, 0};
    s.world.get<SoftBody2D>(b)->velocity = {0, -3000};
    for (int i = 0; i < 40; ++i) {
        s.run(1);
        CHECK(highest(s, a).x < 197.0f);
        CHECK(lowest(s, b).y > -197.0f);
    }
    CHECK(all_finite(s, a));
    CHECK(all_finite(s, b));
}

TEST_CASE("soft2d: it sleeps when still and wakes when pushed, hit or left without support") {
    Sim s;
    Entity ground = add_ground(s.world);
    Entity jelly = add_soft(s.world, "jelly", {0, kGround + 33});
    s.run(300);
    REQUIRE_FALSE(s.awake(jelly));
    const std::vector<Vec2> still = points(s, jelly);
    s.run(30);
    CHECK(points(s, jelly) == still);
    CHECK(s.physics.is_grounded(s.world, jelly));
    CHECK(s.count(CollisionEvent::Phase::End, false, jelly, ground) == 0);

    s.physics.apply_impulse(s.world, jelly, {0, 100, 0});
    CHECK(s.world.get<SoftBody2D>(jelly)->velocity.y > 100.0f);
    s.run(2);
    CHECK(s.awake(jelly));
    CHECK(pos_of(s, jelly).y > still[0].y - 10.0f);

    s.run(300);
    REQUIRE_FALSE(s.awake(jelly));
    Entity box = add_box(s.world, "box", {0, kGround + 120}, {32, 32}, BodyType::Dynamic);
    bool woke = false;
    for (int i = 0; i < 40; ++i) {
        s.run(1);
        woke = woke || s.awake(jelly);
    }
    CHECK(woke);
    s.world.destroy(box);
    s.run(360);
    REQUIRE_FALSE(s.awake(jelly));
    s.world.destroy(ground);
    s.run(60);
    CHECK(pos_of(s, jelly).y < kGround - 50.0f);
    CHECK(s.count(CollisionEvent::Phase::End, false, jelly, ground) >= 1);
}

TEST_CASE("soft2d: pressure keeps the area") {
    auto squeezed = [](float pressure) {
        Sim s;
        add_ground(s.world);
        Entity soft = add_soft(s.world, "soft", {0, kGround + 41}, 40);
        SoftBody2D& b = *s.world.get<SoftBody2D>(soft);
        b.pressure = pressure;
        b.shapeStiffness = 0.05f;
        b.stiffness = 0.3f;
        b.inflation = 1.0f;
        s.run(30);
        Entity crate = add_box(s.world, "crate", {0, kGround + 120}, {96, 32}, BodyType::Dynamic);
        s.world.get<Collider2D>(crate)->density = 3.0f;
        s.run(300);
        return area_ratio(s, soft);
    };
    const float with = squeezed(1.0f), without = squeezed(0.0f);
    CHECK(with > 0.9f);
    CHECK(with < 1.05f);
    CHECK(std::fabs(without - 1.0f) > std::fabs(with - 1.0f) + 0.1f);
}

TEST_CASE("soft2d: plasticity leaves a dent and without it the shape comes back") {
    // How bent the body is after a weight was thrown on it and taken away (or, without the weight, just resting).
    auto after = [](float plasticity, bool hit, std::size_t& numbers) {
        Sim s;
        add_ground(s.world);
        Entity soft = add_soft(s.world, "soft", {0, kGround + 41}, 40);
        SoftBody2D& b = *s.world.get<SoftBody2D>(soft);
        b.plasticity = plasticity;
        b.pressure = 0.6f;
        b.stiffness = 0.6f;
        b.shapeStiffness = 0.5f;
        s.run(60);
        if (hit) {
            Entity weight = add_box(s.world, "weight", {0, kGround + 200}, {40, 40}, BodyType::Dynamic);
            s.world.get<Collider2D>(weight)->density = 8.0f;
            s.world.get<RigidBody2D>(weight)->velocity = {0, -900};
            s.run(30);
            s.world.destroy(weight);
        }
        s.run(300);
        numbers = s.world.get<SoftBody2D>(soft)->dents.size();
        return deformation(s, soft);
    };
    std::size_t numbers = 0;
    const float resting = after(0.0f, false, numbers);
    const float recovered = after(0.0f, true, numbers);
    CHECK(numbers == 0);
    CHECK(recovered < resting + 1.5f);
    const float dented = after(1.0f, true, numbers);
    CHECK(numbers == 48);
    CHECK(dented > resting + 3.0f);
}

TEST_CASE("soft2d: clearing the dents repairs the body") {
    Sim s;
    s.world.settings().gravity2D = {0, 0};
    Entity soft = add_soft(s.world, "soft", {0, 0});
    SoftBody2D& b = *s.world.get<SoftBody2D>(soft);
    b.plasticity = 0.5f;
    std::vector<float> dents(48, 0.0f);
    dents[0] = -10.0f;  // point 0, the rightmost, pushed in
    b.dents.assign(dents.data(), dents.size());
    s.run(120);
    CHECK(shape_of(s, soft)[0].x < 27.0f);  // measured from the centre of the body, which dents do not move
    b.dents.assign(dents.data(), 0);
    s.run(120);
    CHECK(deformation(s, soft) < 1.5f);
}

TEST_CASE("soft2d: a dynamic body and a soft one trade momentum and no energy appears") {
    struct Case {
        const char* name;
        Vec2 box;
        float density;  // of the box
        float height;   // of the box above the centre of the blob
        float blob;     // density of the blob
    };
    const Case cases[] = {
        {"light", {16, 16}, 1.0f, 0.0f, 1.0f},       {"equal masses", {32, 32}, 4.9f, 0.0f, 1.0f},
        {"heavy", {16, 16}, 10.0f, 6.0f, 1.0f},      {"very heavy", {16, 16}, 50.0f, 0.0f, 1.0f},
        {"corner only", {6, 6}, 10.0f, 5.0f, 1.0f},  {"points only", {16, 200}, 1.0f, 0.0f, 1.0f},
        {"heavy blob", {16, 16}, 1.0f, 0.0f, 10.0f}, {"very heavy blob", {32, 32}, 1.0f, 0.0f, 50.0f}};
    for (const Case& c : cases) {
        for (const bool boxMoves : {true, false}) {
            CAPTURE(c.name);
            CAPTURE(boxMoves);
            Sim s;
            s.world.settings().gravity2D = {0, 0};
            Entity soft = add_soft(s.world, "soft", {0, 0}, 40);
            s.world.get<SoftBody2D>(soft)->allowSleep = false;  // falling asleep would take its last momentum
            s.world.get<SoftBody2D>(soft)->density = c.blob;
            Entity box = add_box(s.world, "box", {-90, c.height}, c.box, BodyType::Dynamic);
            s.world.get<Collider2D>(box)->density = c.density;
            s.run(1);
            if (boxMoves)
                s.world.get<RigidBody2D>(box)->velocity = {400, 0};
            else
                s.world.get<SoftBody2D>(soft)->velocity = {-400, 0};
            s.run(1);
            const Motion before = motion(s, soft, box);
            REQUIRE(std::fabs(before.px) > 0.1f);
            float drift = 0.0f, energy = 0.0f;
            for (int i = 0; i < 90; ++i) {
                s.run(1);
                const Motion now = motion(s, soft, box);
                drift = std::max(drift, std::hypot(now.px - before.px, now.py - before.py));
                energy = std::max(energy, now.energy);
            }
            CHECK(drift < 0.02f * std::fabs(before.px));
            CHECK(energy < 1.02f * before.energy);
            CHECK(s.count(CollisionEvent::Phase::Begin, false, soft, box) >= 1);
        }
    }
}

TEST_CASE("soft2d: a body with a joint trades momentum with a soft one like any other") {
    struct Case {
        const char* name;
        Vec2 box;
        float density;      // of the box
        Vec2 tail;          // the body joined behind it
        float tailDensity;  // next to nothing, or a second body as heavy as the first
        JointType2D type;
    };
    const Case cases[] = {{"rope to a trifle", {30, 30}, 4.0f, {4, 4}, 0.01f, JointType2D::Distance},
                          {"rope to its equal", {30, 30}, 4.0f, {30, 30}, 4.0f, JointType2D::Distance},
                          {"hinge to its equal", {30, 30}, 4.0f, {30, 30}, 4.0f, JointType2D::Revolute},
                          {"heavy", {30, 30}, 40.0f, {4, 4}, 0.01f, JointType2D::Weld},
                          {"light", {30, 30}, 0.5f, {30, 30}, 0.5f, JointType2D::Weld}};
    for (const Case& c : cases) {
        for (const bool boxMoves : {true, false}) {
            CAPTURE(c.name);
            CAPTURE(boxMoves);
            Sim s;
            s.world.settings().gravity2D = {0, 0};
            Entity soft = add_soft(s.world, "soft", {0, 0}, 48);
            s.world.get<SoftBody2D>(soft)->allowSleep = false;
            Entity box = add_box(s.world, "box", {-110, 0}, c.box, BodyType::Dynamic);
            s.world.get<Collider2D>(box)->density = c.density;
            Entity tail = add_box(s.world, "tail", {-150, 0}, c.tail, BodyType::Dynamic);
            s.world.get<Collider2D>(tail)->density = c.tailDensity;
            Joint2D& joint = s.world.add<Joint2D>(box);
            joint.type = c.type;
            joint.connected = tail;
            if (c.type != JointType2D::Distance) {
                joint.anchor = {-20, 0};
                joint.connectedAnchor = {20, 0};
            }
            s.run(1);
            if (boxMoves) {
                s.world.get<RigidBody2D>(box)->velocity = {300, 0};
                s.world.get<RigidBody2D>(tail)->velocity = {300, 0};
            } else {
                s.world.get<SoftBody2D>(soft)->velocity = {-300, 0};
            }
            s.run(1);
            // The soft body and the box, plus the box's tail.
            auto all = [&] {
                Motion m = motion(s, soft, box);
                const Motion withTail = motion(s, soft, tail);
                const SoftBody2D& sb = *s.world.get<SoftBody2D>(soft);
                const float point =
                    soft_body2d_area(sb.rt.rest) / 10000.0f / static_cast<float>(sb.rt.points.size());  // density 1
                for (const Vec2& v : sb.rt.velocities) {
                    m.px -= point * v.x;
                    m.py -= point * v.y;
                    m.energy -= 0.5f * point * (v.x * v.x + v.y * v.y);
                }
                m.px += withTail.px;
                m.py += withTail.py;
                m.energy += withTail.energy;
                return m;
            };
            const Motion before = all();
            REQUIRE(std::fabs(before.px) > 0.1f);
            float drift = 0.0f, energy = 0.0f;
            for (int i = 0; i < 90; ++i) {
                s.run(1);
                const Motion now = all();
                drift = std::max(drift, std::hypot(now.px - before.px, now.py - before.py));
                energy = std::max(energy, now.energy);
            }
            CHECK(drift < 0.02f * std::fabs(before.px));
            CHECK(energy < 1.02f * before.energy);
            CHECK(s.count(CollisionEvent::Phase::Begin, false, soft, box) >= 1);
        }
    }
}

TEST_CASE("soft2d: a character that keeps its speed pushes a jelly and is never thrown back") {
    for (const bool gravity : {true, false}) {
        CAPTURE(gravity);
        Sim s;
        if (!gravity) s.world.settings().gravity2D = {0, 0};
        add_ground(s.world);
        Entity jelly = add_soft(s.world, "jelly", {0, kGround + 33});
        Entity player = add_box(s.world, "player", {-100, kGround + 24}, {24, 48}, BodyType::Dynamic);
        s.world.get<RigidBody2D>(player)->fixedRotation = true;
        s.run(30);
        const float from = pos_of(s, jelly).x;
        float slowest = 0.0f, fastest = 0.0f;
        for (int i = 0; i < 120; ++i) {
            s.world.get<RigidBody2D>(player)->velocity.x = 200.0f;
            s.run(1);
            const float speed = s.world.get<RigidBody2D>(player)->velocity.x;
            slowest = std::min(slowest, speed);
            // With gravity the player ends up riding the rolling jelly, whose top moves at twice the speed of its
            // centre: friction may carry it a little faster there. The bound holds while its feet are on the ground.
            if (!gravity || pos_of(s, player).y < kGround + 26.0f) fastest = std::max(fastest, speed);
        }
        CHECK(slowest > -0.5f);
        CHECK(fastest < 200.5f);
        CHECK(pos_of(s, jelly).x > from + 150.0f);
    }
}

TEST_CASE("soft2d: a kinematic character stands on a soft body") {
    Sim s;
    add_ground(s.world);
    Entity jelly = add_soft(s.world, "jelly", {0, kGround + 33});
    s.run(120);
    const float top = highest(s, jelly).y;
    Entity hero = add_box(s.world, "hero", {0, top + 30}, {48, 32}, BodyType::Kinematic);
    s.world.get<RigidBody2D>(hero)->velocity = {0, -60};
    s.run(20);  // 20 units down: its bottom edge ends 6 units below where the top of the jelly was
    s.world.get<RigidBody2D>(hero)->velocity = {0, 0};
    s.run(180);
    CHECK(pos_of(s, hero).y == doctest::Approx(top + 10.0f).epsilon(0.02));
    CHECK(s.physics.is_grounded(s.world, hero));
    CHECK(highest(s, jelly).y < top - 3.0f);
    CHECK(inside_box(s, jelly, hero) < 3.0f);
    CHECK(area_ratio(s, jelly) > 0.6f);
    CHECK(lowest(s, jelly).y > kGround - 3.0f);
    CHECK(length(s.world.get<SoftBody2D>(jelly)->velocity) < 8.0f);
    s.world.destroy(hero);
    s.run(180);
    CHECK(highest(s, jelly).y > top - 3.0f);
}

TEST_CASE("soft2d: a mirrored body is mirrored, not turned over") {
    auto make = [](Sim& s, Vec2 scale, bool parented) {
        s.world.settings().gravity2D = {0, 0};
        Entity e = add_triangle(s.world, "tri", {0, 0});
        if (parented) {
            Entity parent = s.world.create("parent", "parent");
            s.world.get<Transform>(parent)->scale = {scale.x, scale.y, 1};
            s.world.set_parent(e, parent);
        } else {
            s.world.get<Transform>(e)->scale = {scale.x, scale.y, 1};
        }
        return e;
    };
    Sim plain;
    const Entity p = make(plain, {1, 1}, false);
    plain.run(10);
    const std::vector<Vec2> shape = shape_of(plain, p);
    CHECK(shape_gap(shape, shape, -1.0f) > 10.0f);  // the triangle is not its own mirror image

    for (const bool parented : {false, true}) {
        CAPTURE(parented);
        Sim x, y;
        const Entity ex = make(x, {-1, 1}, parented), ey = make(y, {1, -1}, parented);
        x.run(10);
        y.run(10);
        CHECK(shape_gap(shape, shape_of(x, ex), -1.0f, 1.0f) < 0.5f);
        CHECK(shape_gap(shape, shape_of(y, ey), 1.0f, -1.0f) < 0.5f);
        CHECK(soft_body2d_area(points(x, ex)) > 0.0f);
    }

    // Turned over while it flies: it keeps going.
    Sim live;
    const Entity e = make(live, {1, 1}, false);
    live.run(2);
    live.world.get<SoftBody2D>(e)->velocity = {60, 0};
    live.run(30);
    const float at = pos_of(live, e).x;
    live.world.get<Transform>(e)->scale = {-1, 1, 1};
    live.run(1);
    CHECK(pos_of(live, e).x == doctest::Approx(at + 1.0f).epsilon(0.02));
    CHECK(live.world.get<SoftBody2D>(e)->velocity.x == doctest::Approx(60.0f).epsilon(0.02));
    CHECK(std::fabs(live.world.get<Transform>(e)->rotation.z) < 0.5f);
    CHECK(shape_gap(shape, shape_of(live, e), -1.0f, 1.0f) < 0.5f);
}

TEST_CASE("soft2d: a body under a mirrored parent writes its rotation the right way round") {
    Sim s;
    add_ground(s.world);
    Entity parent = s.world.create("parent", "parent");
    s.world.get<Transform>(parent)->scale = {-1, 1, 1};
    Entity e = add_triangle(s.world, "tri", {0, kGround + 80});
    s.world.get<SoftBody2D>(e)->fixedRotation = false;
    s.world.set_parent(e, parent);
    s.world.get<Transform>(e)->rotation.z = 40.0f;
    for (int i = 0; i < 120; ++i) {
        s.run(1);
        const Mat4 m = s.world.world_matrix(e);
        const float world = degrees(std::atan2(-m.at(0, 1), -m.at(0, 0)));
        float off = degrees(s.world.get<SoftBody2D>(e)->rt.angle) - world;
        off -= 360.0f * std::floor((off + 180.0f) / 360.0f);
        CHECK(std::fabs(off) < 0.5f);
    }
    CHECK(all_finite(s, e));
}

TEST_CASE("soft2d: written dents never push the body, and a dented body loads as it was saved") {
    Sim s;
    s.world.settings().gravity2D = {0, 0};
    Entity soft = add_soft(s.world, "soft", {0, 0});
    SoftBody2D& b = *s.world.get<SoftBody2D>(soft);
    b.plasticity = 0.5f;
    b.allowSleep = false;
    std::vector<float> dents(48, 0.0f);
    dents[0] = -2.0f;
    dents[2] = -7.0f;
    b.dents.assign(dents.data(), dents.size());
    s.run(360);
    CHECK(length(s.world.get<SoftBody2D>(soft)->velocity) < 0.5f);
    CHECK(std::fabs(pos_of(s, soft).x) < 1.0f);
    CHECK(std::fabs(pos_of(s, soft).y) < 1.0f);

    const Json saved = save_scene(s.world);
    Sim l;
    REQUIRE(load_scene(l.world, saved, "<memory>").ok());
    const Entity loaded = l.world.find("soft");
    l.run(1);
    CHECK(shape_gap(l.world.get<SoftBody2D>(loaded)->rt.plastic, b.rt.plastic) < 0.1f);
    const Vec3 at = pos_of(l, loaded);
    l.run(360);
    CHECK(length(pos_of(l, loaded) - at) < 1.0f);
    CHECK(length(l.world.get<SoftBody2D>(loaded)->velocity) < 0.5f);
    CHECK(shape_gap(l.world.get<SoftBody2D>(loaded)->rt.plastic, b.rt.plastic) < 0.1f);
    CHECK(shape_gap(shape_of(l, loaded), shape_of(s, soft)) < 0.5f);
}

TEST_CASE("soft2d: a scene loaded again starts its soft bodies anew") {
    Sim s;
    add_ground(s.world);
    add_soft(s.world, "jelly", {0, kGround + 60});
    const Json file = save_scene(s.world);
    s.run(420);
    REQUIRE_FALSE(s.awake(s.world.find("jelly")));

    Json edited = file;
    bool changed = false;
    for (Json& entity : edited["entities"])
        if (entity["id"] == "jelly") {
            entity["components"]["SoftBody2D"]["radius"] = 48;
            changed = true;
        }
    REQUIRE(changed);
    s.physics.reset();
    REQUIRE(load_scene(s.world, edited, "<memory>").ok());
    s.events.clear();
    s.run(420);
    const Entity jelly = s.world.find("jelly"), ground = s.world.find("ground");
    CHECK(highest(s, jelly).x - lowest(s, jelly).x > 90.0f);
    CHECK(lowest(s, jelly).y > kGround - 1.5f);
    CHECK_FALSE(s.awake(jelly));
    CHECK(s.count(CollisionEvent::Phase::Begin, false, jelly, ground) ==
          s.count(CollisionEvent::Phase::End, false, jelly, ground) + 1);
}

TEST_CASE("soft2d: a sleeping body does not miss what happens around it") {
    Sim s;
    Entity ground = add_ground(s.world);
    Entity jelly = add_soft(s.world, "jelly", {0, kGround + 33});

    SUBCASE("a sensor that crosses it") {
        s.run(300);
        REQUIRE_FALSE(s.awake(jelly));
        Entity zone = add_box(s.world, "zone", {-90, kGround + 30}, {20, 20}, BodyType::Dynamic);
        s.world.get<Collider2D>(zone)->isTrigger = true;
        s.world.get<RigidBody2D>(zone)->gravityScale = 0.0f;
        s.world.get<RigidBody2D>(zone)->velocity = {200, 0};
        s.run(90);
        CHECK(s.count(CollisionEvent::Phase::Begin, true, zone, jelly) == 1);
        CHECK(s.count(CollisionEvent::Phase::End, true, zone, jelly) == 1);
    }
    SUBCASE("a soft support that is moved, shrunk or destroyed") {
        for (const int what : {0, 1, 2}) {
            CAPTURE(what);
            Sim t;
            add_ground(t.world);
            add_box(t.world, "wallL", {-40, kGround + 100}, {10, 200}, BodyType::Static, false);
            add_box(t.world, "wallR", {40, kGround + 100}, {10, 200}, BodyType::Static, false);
            Entity under = add_soft(t.world, "under", {0, kGround + 33});
            Entity over = add_soft(t.world, "over", {0, kGround + 100});
            t.run(600);
            REQUIRE_FALSE(t.awake(under));
            REQUIRE_FALSE(t.awake(over));
            const float y = pos_of(t, over).y;
            if (what == 0) t.world.get<Transform>(under)->position = {500, kGround + 33, 0};
            if (what == 1) t.world.get<SoftBody2D>(under)->radius = 8.0f;
            if (what == 2) t.world.destroy(under);
            t.run(120);
            CHECK(pos_of(t, over).y < y - 25.0f);
        }
    }
    SUBCASE("switched off while its floor goes, and on again") {
        s.run(300);
        REQUIRE_FALSE(s.awake(jelly));
        s.world.get<SoftBody2D>(jelly)->enabled = false;
        s.run(2);
        s.world.destroy(ground);
        s.run(2);
        s.world.get<SoftBody2D>(jelly)->enabled = true;
        s.run(60);
        CHECK(pos_of(s, jelly).y < kGround - 50.0f);
    }
    SUBCASE("a body that creeps into it") {
        s.run(300);
        REQUIRE_FALSE(s.awake(jelly));
        const float from = pos_of(s, jelly).x;
        const float left = lowest(s, jelly).x;
        Entity box = add_box(s.world, "box", {left - 12, kGround + 30}, {20, 20}, BodyType::Dynamic);
        s.world.get<RigidBody2D>(box)->gravityScale = 0.0f;
        s.world.get<RigidBody2D>(box)->velocity = {5.8f, 0};
        float inside = 0.0f;
        bool woke = false;
        for (int i = 0; i < 600; ++i) {
            s.run(1);
            woke = woke || s.awake(jelly);
            inside = std::max(inside, inside_box(s, jelly, box));
        }
        CHECK(woke);
        CHECK(inside < 3.0f);
        CHECK(pos_of(s, box).x < pos_of(s, jelly).x - 20.0f);
        CHECK(pos_of(s, jelly).x >= from - 0.5f);
    }
}

TEST_CASE("soft2d: absurd velocities and forces are cut down, not spread") {
    Sim s;
    s.world.settings().gravity2D = {0, 0};
    Entity jelly = add_soft(s.world, "jelly", {0, 0});
    s.run(1);
    auto sound = [&] {
        CHECK(all_finite(s, jelly));
        const Vec2 v = s.world.get<SoftBody2D>(jelly)->velocity;
        CHECK(std::isfinite(v.x));
        CHECK(length(v) <= 20001.0f);
        CHECK(std::isfinite(pos_of(s, jelly).x));
        CHECK(std::fabs(pos_of(s, jelly).x) < 1.0e5f);
    };
    s.physics.apply_force(s.world, jelly, {1e38f, 1e38f, 0});
    s.physics.apply_force(s.world, jelly, {3e38f, 0, 0});
    s.run(1);
    sound();
    s.physics.apply_impulse(s.world, jelly, {-1e38f, 0, 0});
    s.run(1);
    sound();
    s.physics.set_velocity(s.world, jelly, {1e30f, 0, 0});
    s.run(1);
    sound();
    s.world.get<SoftBody2D>(jelly)->velocity = {0, -1e30f};
    s.run(1);
    sound();
    s.world.get<SoftBody2D>(jelly)->gravityScale = 1e30f;
    s.world.settings().gravity2D = {0, -980};
    s.run(5);
    sound();
}

TEST_CASE("soft2d: one-way platforms, layers and masks") {
    Sim s;
    add_ground(s.world, -200.0f);
    Entity plat = add_box(s.world, "plat", {0, 0}, {300, 16}, BodyType::Static, false);
    s.world.get<Collider2D>(plat)->oneWay = true;
    Entity above = add_soft(s.world, "above", {-60, 90});
    Entity below = add_soft(s.world, "below", {60, -120});
    s.run(1);
    s.world.get<SoftBody2D>(below)->velocity = {0, 700};
    float highestY = -1e9f;
    for (int i = 0; i < 30; ++i) {
        s.run(1);
        highestY = std::max(highestY, pos_of(s, below).y);
    }
    CHECK(highestY > 40.0f);  // went through from below
    s.run(240);
    CHECK(lowest(s, above).y > 6.0f);
    CHECK(lowest(s, below).y > 6.0f);
    CHECK(s.physics.is_grounded(s.world, above));

    Sim l;
    Entity ground = add_ground(l.world);
    l.world.get<Collider2D>(ground)->layer = 3;
    Entity through = add_soft(l.world, "through", {0, kGround + 40});
    l.world.get<SoftBody2D>(through)->mask = 1;  // layer 0 only
    Entity on = add_soft(l.world, "on", {200, kGround + 40});
    l.world.get<SoftBody2D>(on)->mask = 1 << 3;
    l.run(60);
    CHECK(pos_of(l, through).y < kGround - 40.0f);
    CHECK(lowest(l, on).y > kGround - 2.0f);
}

TEST_CASE("soft2d: sensors report it and do not push it") {
    Sim s;
    s.world.settings().gravity2D = {0, 0};
    Entity zone = add_box(s.world, "zone", {100, 0}, {40, 200}, BodyType::Static, false);
    s.world.get<Collider2D>(zone)->isTrigger = true;
    Entity jelly = add_soft(s.world, "jelly", {0, 0});
    s.run(1);
    s.world.get<SoftBody2D>(jelly)->velocity = {200, 0};
    s.world.get<SoftBody2D>(jelly)->linearDamping = 0.0f;
    s.run(90);
    CHECK(pos_of(s, jelly).x > 250.0f);
    CHECK(s.world.get<SoftBody2D>(jelly)->velocity.x == doctest::Approx(200.0f).epsilon(0.01));
    CHECK(s.count(CollisionEvent::Phase::Begin, true, zone, jelly) == 1);
    CHECK(s.count(CollisionEvent::Phase::End, true, zone, jelly) == 1);
    for (const CollisionEvent& e : s.events)
        if (e.trigger) CHECK(e.a == zone);
}

TEST_CASE("soft2d: raycasts, shape casts and overlaps see the outline") {
    Sim s;
    s.world.settings().gravity2D = {0, 0};
    Entity jelly = add_soft(s.world, "jelly", {100, 0});
    add_box(s.world, "behind", {300, 0}, {20, 200}, BodyType::Static, false);
    s.run(2);
    const auto hit = s.physics.raycast2d(s.world, {0, 0}, {400, 0});
    REQUIRE(hit.has_value());
    CHECK(hit->entity == jelly);
    CHECK(hit->distance == doctest::Approx(68.0f).epsilon(0.02));
    CHECK(hit->normal.x < -0.9f);
    const auto all = s.physics.raycast2d_all(s.world, {0, 0}, {400, 0});
    REQUIRE(all.size() == 2);
    CHECK(all[0].entity == jelly);
    CHECK_FALSE(s.physics.raycast2d(s.world, {100, 0}, {100, 200}).has_value());  // from inside
    RaycastOptions ignore;
    ignore.ignore = jelly;
    CHECK(s.physics.raycast2d(s.world, {0, 0}, {400, 0}, ignore)->entity != jelly);
    CHECK_FALSE(s.physics.raycast2d(s.world, {0, 0}, {200, 0}, 1 << 5).has_value());

    CastShape circle;
    circle.radius = 10.0f;
    const auto swept = s.physics.shape_cast2d(s.world, circle, {0, 0}, {400, 0});
    REQUIRE(swept.has_value());
    CHECK(swept->entity == jelly);
    CHECK(swept->distance == doctest::Approx(58.0f).epsilon(0.02));
    CastShape square;
    square.kind = CastShape::Kind::Box;
    square.size = {20, 20, 0};
    const auto boxed = s.physics.shape_cast2d(s.world, square, {0, 0}, {400, 0});
    REQUIRE(boxed.has_value());
    CHECK(boxed->entity == jelly);
    CHECK(boxed->distance == doctest::Approx(58.0f).epsilon(0.03));

    CHECK(s.physics.overlap_circle2d(s.world, {100, 0}, 4).size() == 1);  // inside
    CHECK(s.physics.overlap_circle2d(s.world, {140, 0}, 10).size() == 1);
    CHECK(s.physics.overlap_circle2d(s.world, {150, 0}, 10).empty());
    CHECK(s.physics.overlap_box2d(s.world, {120, -5, 20, 10}).size() == 1);
    CHECK(s.physics.overlap_box2d(s.world, {140, -5, 20, 10}).empty());

    bool outline = false;
    for (const Physics::DebugShape& d : s.physics.debug_shapes(s.world))
        outline = outline || (d.kind == Physics::DebugShape::Polyline && d.points.size() == 24);
    CHECK(outline);
}

TEST_CASE("soft2d: forces, velocities and teleports from gameplay") {
    Sim s;
    s.world.settings().gravity2D = {0, 0};
    Entity jelly = add_soft(s.world, "jelly", {0, 0});
    s.run(1);
    for (int i = 0; i < 30; ++i) {
        s.physics.apply_force(s.world, jelly, {1.0f, 0, 0});
        s.run(1);
    }
    CHECK(s.world.get<SoftBody2D>(jelly)->velocity.x > 0.5f);
    s.physics.set_velocity(s.world, jelly, {0, 120, 0});
    s.run(30);
    CHECK(s.world.get<SoftBody2D>(jelly)->velocity.y == doctest::Approx(120.0f).epsilon(0.01));
    CHECK(std::fabs(s.world.get<SoftBody2D>(jelly)->velocity.x) < 0.01f);

    s.world.get<Transform>(jelly)->position = {500, -300, 0};
    s.world.get<Transform>(jelly)->rotation.z = 90.0f;
    s.run(1);
    CHECK(pos_of(s, jelly).x == doctest::Approx(500.0f).epsilon(0.01));
    CHECK(pos_of(s, jelly).y == doctest::Approx(-298.0f).epsilon(0.01));
    CHECK(lowest(s, jelly).x > 460.0f);
    CHECK(highest(s, jelly).x < 540.0f);
    CHECK(s.world.get<Transform>(jelly)->rotation.z == doctest::Approx(90.0f).epsilon(0.05));
}

TEST_CASE("soft2d: time scale, scale, disabling and destroying") {
    Sim s;
    add_ground(s.world);
    Entity jelly = add_soft(s.world, "jelly", {0, 0});
    Entity big = add_soft(s.world, "big", {200, 0});
    s.world.get<Transform>(big)->scale = {2, 2, 1};
    s.run(5);
    CHECK(highest(s, big).x - lowest(s, big).x == doctest::Approx(128.0f).epsilon(0.05));
    const std::vector<Vec2> frozen = points(s, jelly);
    s.run(10, 0.0f);  // paused
    CHECK(points(s, jelly) == frozen);
    s.run(200);
    CHECK(s.physics.is_grounded(s.world, jelly));

    s.world.get<SoftBody2D>(jelly)->enabled = false;
    s.run(2);
    CHECK_FALSE(s.physics.raycast2d(s.world, {0, 0}, {0, kGround + 1}).has_value());
    CHECK_FALSE(s.physics.is_grounded(s.world, jelly));
    s.world.get<SoftBody2D>(jelly)->enabled = true;
    s.run(2);
    CHECK(s.physics.raycast2d(s.world, {0, 100}, {0, kGround + 1}).has_value());

    s.events.clear();
    s.world.destroy(big);
    s.run(1);
    bool ended = false;
    for (const CollisionEvent& e : s.events) ended = ended || (e.phase == CollisionEvent::Phase::End && e.a == big);
    CHECK(ended);
    CHECK(s.physics.overlap_circle2d(s.world, {200, kGround + 20}, 100).size() == 1);  // the ground only
}

TEST_CASE("soft2d: a broken outline is put right and a body with another collider is left alone") {
    Sim s;
    add_ground(s.world);
    Entity jelly = add_soft(s.world, "jelly", {0, kGround + 40});
    s.run(5);
    SoftBody2DRuntime& rt = s.world.get<SoftBody2D>(jelly)->rt;
    std::reverse(rt.points.begin(), rt.points.end());  // inside out
    s.run(30);
    CHECK(soft_body2d_area(rt.points) > 0.5f * soft_body2d_area(rt.rest));
    for (Vec2& p : rt.points) p = rt.center;  // every side of length zero
    s.run(30);
    CHECK(all_finite(s, jelly));
    CHECK(area_ratio(s, jelly) > 0.5f);
    rt.velocities[3].x = std::numeric_limits<float>::quiet_NaN();
    s.run(30);
    CHECK(all_finite(s, jelly));

    Entity both = add_soft(s.world, "both", {300, 100});
    s.world.add<RigidBody2D>(both);
    s.world.add<Collider2D>(both);
    Entity empty = add_soft(s.world, "empty", {500, 100});
    s.world.get<SoftBody2D>(empty)->shape = SoftBody2DShape::Polygon;  // no points
    s.run(10);
    CHECK(s.world.get<SoftBody2D>(both)->rt.points.empty());
    CHECK(s.world.get<SoftBody2D>(empty)->rt.points.empty());
    CHECK(pos_of(s, both).y < 100.0f);  // the rigid body it also is

    Entity wild = add_soft(s.world, "wild", {-300, 0});
    SoftBody2D& w = *s.world.get<SoftBody2D>(wild);
    w.stiffness = 1e30f;
    w.pressure = std::numeric_limits<float>::quiet_NaN();
    w.inflation = 1e30f;
    w.density = -5.0f;
    w.gravityScale = 1.0f;
    w.layer = 1000;
    s.run(120);
    CHECK(all_finite(s, wild));
}

TEST_CASE("soft2d: a rebase in the middle of a simulation changes nothing but the coordinates") {
    auto build = [](Sim& s) {
        add_ground(s.world);
        add_box(s.world, "box", {20, kGround + 16}, {32, 32}, BodyType::Dynamic);
        add_soft(s.world, "a", {-30, 0});
        add_soft(s.world, "b", {0, 90});
    };
    Sim plain, moved;
    build(plain);
    build(moved);
    const Vec3 offset{1024, 512, 0};
    for (int i = 0; i < 180; ++i) {
        if (i == 40 || i == 150) {
            const Vec3 by = i == 40 ? offset : -offset;
            moved.world.rebase(by);
            moved.physics.origin_shifted(moved.world, by);
        }
        plain.run(1);
        moved.run(1);
    }
    for (const char* id : {"a", "b"}) {
        const Entity x = plain.world.find(id), y = moved.world.find(id);
        CHECK(std::fabs(pos_of(moved, y).x - pos_of(plain, x).x) < 3.0f);
        CHECK(std::fabs(pos_of(moved, y).y - pos_of(plain, x).y) < 3.0f);
        CHECK(moved.awake(y) == plain.awake(x));
    }
}

namespace {

std::uint64_t soft_replay() {
    Sim s;
    add_ground(s.world);
    add_box(s.world, "wall", {150, kGround + 60}, {20, 120}, BodyType::Static, false);
    add_box(s.world, "crate", {40, kGround + 200}, {40, 40}, BodyType::Dynamic);
    const SoftBody2DPreset presets[] = {SoftBody2DPreset::Jelly, SoftBody2DPreset::Slime, SoftBody2DPreset::Balloon,
                                        SoftBody2DPreset::Tyre};
    for (int i = 0; i < 4; ++i) {
        Entity e = add_soft(s.world, "s" + std::to_string(i), {-60.0f + 40.0f * i, kGround + 60.0f + 45.0f * i}, 24,
                            presets[i], 16);
        s.world.get<SoftBody2D>(e)->velocity = {90.0f - 40.0f * i, 0};
        s.world.get<Transform>(e)->rotation.z = 17.0f * i;
    }
    s.run(240);
    return world_state_hash(s.world).hash;
}

}  // namespace

// A static box whose top is at kGround and that is `thickness` thick.
Entity add_floor(World& w, float thickness) {
    return add_box(w, "floor", {0, kGround - thickness / 2}, {600, thickness}, BodyType::Static, false);
}

// Momentum and kinetic energy of soft bodies (default ppm, world units).
Motion motion_of(const Sim& s, std::initializer_list<Entity> bodies) {
    Motion m;
    for (const Entity e : bodies) {
        const SoftBody2D& sb = *s.world.get<SoftBody2D>(e);
        const float density = sb.density > 0.0f ? sb.density : 1.0f;
        const float point = density * soft_body2d_area(sb.rt.rest) / 10000.0f / static_cast<float>(sb.rt.points.size());
        for (const Vec2& v : sb.rt.velocities) {
            m.px += point * v.x;
            m.py += point * v.y;
            m.energy += 0.5f * point * (v.x * v.x + v.y * v.y);
        }
    }
    return m;
}

TEST_CASE("soft2d: a ball under a falling jelly stays on its floor, however thin") {
    for (const float thickness : {16.0f, 8.0f, 4.0f}) {
        for (const float density : {1.0f, 20.0f}) {
            CAPTURE(thickness);
            CAPTURE(density);
            Sim s;
            add_floor(s.world, thickness);
            Entity ball = add_box(s.world, "ball", {0, kGround + 8}, {16, 16}, BodyType::Dynamic);
            s.world.get<Collider2D>(ball)->shape = ColliderShape::Circle;
            s.world.get<Collider2D>(ball)->radius = 8.0f;
            s.run(30);
            Entity jelly = add_soft(s.world, "jelly", {0, kGround + 100}, 48.0f);
            s.world.get<SoftBody2D>(jelly)->density = density;
            float low = 1.0e9f, jump = 0.0f;
            for (int i = 0; i < 180; ++i) {
                const Vec3 before = pos_of(s, ball);
                s.run(1);
                jump = std::max(jump, std::fabs(pos_of(s, ball).x - before.x));
                // It may roll off the end of the floor; what is checked is that it does not go through it.
                if (std::fabs(pos_of(s, ball).x) < 280.0f) low = std::min(low, pos_of(s, ball).y);
            }
            CHECK(low > kGround + 6.0f);
            CHECK(jump < 20.0f);  // it rolls out from under, it does not turn up somewhere else
            CHECK(pos_of(s, jelly).y > kGround);
            CHECK(all_finite(s, jelly));
        }
    }
}

TEST_CASE("soft2d: a soft body crushed flat stays on its side of the floor") {
    for (const float thickness : {16.0f, 8.0f}) {
        CAPTURE(thickness);
        Sim s;
        add_floor(s.world, thickness);
        Entity small = add_soft(s.world, "small", {0, kGround + 20}, 19.0f);
        s.world.get<SoftBody2D>(small)->density = 0.8f;
        Entity low = add_box(s.world, "low", {0, kGround + 90}, {58, 59}, BodyType::Dynamic);
        Entity high = add_box(s.world, "high", {0, kGround + 200}, {58, 43}, BodyType::Dynamic);
        s.world.get<Collider2D>(high)->density = 3.3f;
        Entity top = add_soft(s.world, "top", {0, kGround + 300}, 32.0f);
        float lowest_point = 1.0e9f;
        for (int i = 0; i < 240; ++i) {
            s.run(1);
            lowest_point = std::min(lowest_point, lowest(s, small).y);
        }
        CHECK(lowest_point > kGround - 4.0f);
        CHECK(pos_of(s, low).y > kGround);
        CHECK(pos_of(s, high).y > kGround);
        CHECK(pos_of(s, top).y > kGround);
    }
}

TEST_CASE("soft2d: a soft character cannot push a crate into a thin wall") {
    for (const float thickness : {16.0f, 8.0f, 4.0f}) {
        CAPTURE(thickness);
        Sim s;
        add_ground(s.world);
        add_box(s.world, "wall", {100 + thickness / 2, kGround + 100}, {thickness, 200}, BodyType::Static, false);
        Entity crate = add_box(s.world, "crate", {90, kGround + 8}, {16, 16}, BodyType::Dynamic);
        Entity jelly = add_soft(s.world, "jelly", {-40, kGround + 33});
        s.world.get<SoftBody2D>(jelly)->fixedRotation = true;
        s.world.get<SoftBody2D>(jelly)->allowSleep = false;
        s.run(20);
        float furthest = 0.0f;
        for (int i = 0; i < 180; ++i) {
            SoftBody2D& sb = *s.world.get<SoftBody2D>(jelly);
            sb.velocity = {200.0f, sb.velocity.y};
            s.run(1);
            furthest = std::max(furthest, pos_of(s, crate).x);
        }
        CHECK(furthest < 93.5f);  // touching the wall is at 92
        CHECK(pos_of(s, jelly).x < 100.0f);
    }
}

TEST_CASE("soft2d: a row of crates against a wall holds like the wall") {
    Sim s;
    add_ground(s.world);
    add_box(s.world, "wall", {104, kGround + 100}, {8, 200}, BodyType::Static, false);
    Entity by_wall = add_box(s.world, "far", {92, kGround + 8}, {16, 16}, BodyType::Dynamic);
    Entity behind = add_box(s.world, "near", {76, kGround + 8}, {16, 16}, BodyType::Dynamic);
    Entity jelly = add_soft(s.world, "jelly", {-40, kGround + 33});
    s.world.get<SoftBody2D>(jelly)->density = 20.0f;
    s.world.get<SoftBody2D>(jelly)->allowSleep = false;
    s.run(20);
    float furthest = 0.0f, closest = 1.0e9f;
    for (int i = 0; i < 180; ++i) {
        SoftBody2D& sb = *s.world.get<SoftBody2D>(jelly);
        sb.velocity = {200.0f, sb.velocity.y};
        s.run(1);
        furthest = std::max(furthest, pos_of(s, by_wall).x);
        closest = std::min(closest, pos_of(s, by_wall).x - pos_of(s, behind).x);
    }
    CHECK(furthest < 93.5f);
    CHECK(closest > 13.0f);  // neither was moved into the other
}

TEST_CASE("soft2d: thin capsules, tilemap floors and kinematic platforms hold a rigid body under a soft one") {
    for (const int kind : {0, 1, 2, 3}) {  // thin capsule, tilemap, platform going up, platform going down
        CAPTURE(kind);
        Sim s;
        Entity platform = kNullEntity;
        if (kind == 0) {
            Entity floor = add_box(s.world, "floor", {0, kGround - 3}, {6, 600}, BodyType::Static, false);
            s.world.get<Collider2D>(floor)->shape = ColliderShape::Capsule;
            s.world.get<Transform>(floor)->rotation.z = 90.0f;
        } else if (kind == 1) {
            Entity map = s.world.create("map", "map");
            s.world.get<Transform>(map)->position = {-320, kGround, 0};
            Tilemap& tm = s.world.add<Tilemap>(map);
            tm.tileSize = {16, 8};
            tm.solidTiles = {1};
            set_tilemap_grid(tm, 40, 1, std::vector<int>(40, 1));
        } else {
            platform = add_box(s.world, "platform", {0, kGround - 4}, {600, 8}, BodyType::Kinematic);
        }
        Entity box = add_box(s.world, "box", {0, kGround + 9}, {16, 16}, BodyType::Dynamic);
        s.run(30);
        if (kind >= 2) s.world.get<RigidBody2D>(platform)->velocity.y = kind == 2 ? 40.0f : -40.0f;
        Entity jelly = add_soft(s.world, "jelly", {0, kGround + 110}, 48.0f);
        s.world.get<SoftBody2D>(jelly)->density = 10.0f;
        const float top = kind == 1 ? kGround + 0.0f : kGround;
        float low = 1.0e9f;
        for (int i = 0; i < 90; ++i) {
            s.run(1);
            const float surface = kind >= 2 ? pos_of(s, platform).y + 4 : top;
            low = std::min(low, pos_of(s, box).y - surface);
        }
        CHECK(low > 5.5f);  // half of the box, less what Box2D lets a contact sink
        CHECK(all_finite(s, jelly));
    }
}

TEST_CASE("soft2d: a soft body tips a plank over its pivot") {
    Sim s;
    add_ground(s.world);
    add_box(s.world, "pivot", {0, kGround + 20}, {16, 40}, BodyType::Static, false);
    Entity plank = add_box(s.world, "plank", {0, kGround + 44}, {160, 8}, BodyType::Dynamic);
    s.run(60);
    Entity jelly = add_soft(s.world, "jelly", {60, kGround + 90}, 24.0f);
    s.world.get<SoftBody2D>(jelly)->density = 2.0f;
    float lowest_turn = 0.0f;
    for (int i = 0; i < 120; ++i) {
        s.run(1);
        lowest_turn = std::min(lowest_turn, s.world.get<Transform>(plank)->rotation.z);
    }
    CHECK(lowest_turn < -10.0f);  // it tips towards the side the jelly fell on
    CHECK(all_finite(s, jelly));
}

TEST_CASE("soft2d: soft bodies trade momentum by their true masses, and no energy appears") {
    struct Case {
        float radiusA, densityA, radiusB, densityB, speedA, speedB;
    };
    const Case cases[] = {
        {32, 1, 32, 1, 300, 0},  {32, 4, 32, 1, 200, 0},   {32, 1, 32, 4, 200, 0},      {32, 20, 32, 1, 200, 0},
        {32, 1, 32, 20, 200, 0}, {32, 100, 32, 1, 200, 0}, {32, 1, 32, 100, 200, 0},    {12, 1, 64, 1, 300, 0},
        {64, 1, 12, 1, 300, 0},  {40, 1, 40, 20, 200, 0},  {32, 1, 32, 100, 600, -100},
    };
    for (const Case& c : cases) {
        CAPTURE(c.radiusA);
        CAPTURE(c.densityA);
        CAPTURE(c.radiusB);
        CAPTURE(c.densityB);
        Sim s;
        s.world.settings().gravity2D = {0, 0};
        Entity a = add_soft(s.world, "a", {-c.radiusA - c.radiusB - 10, 0}, c.radiusA);
        Entity b = add_soft(s.world, "b", {0, 7}, c.radiusB);
        s.world.get<SoftBody2D>(a)->density = c.densityA;
        s.world.get<SoftBody2D>(b)->density = c.densityB;
        s.world.get<SoftBody2D>(a)->allowSleep = false;  // sleeping takes away the little a heavy one is left with
        s.world.get<SoftBody2D>(b)->allowSleep = false;
        s.run(1);
        s.physics.set_velocity(s.world, a, {c.speedA, 0, 0});
        s.physics.set_velocity(s.world, b, {c.speedB, 0, 0});
        s.run(1);
        const Motion before = motion_of(s, {a, b});
        const float scale = std::fabs(before.px) + 1.0e-3f;
        float most = before.energy, drift = 0.0f;
        bool met = false;
        for (int i = 0; i < 120; ++i) {
            s.run(1);
            const Motion now = motion_of(s, {a, b});
            most = std::max(most, now.energy);
            drift = std::max(drift, std::max(std::fabs(now.px - before.px), std::fabs(now.py - before.py)));
            met = met || !s.events.empty();
        }
        CHECK(met);
        CHECK(drift < 0.02f * scale);
        CHECK(most < before.energy * 1.01f);
    }
}

TEST_CASE("soft2d: a heavy soft body rests steadily on a light one") {
    for (const float density : {4.0f, 20.0f, 100.0f}) {
        CAPTURE(density);
        Sim s;
        add_ground(s.world);
        // Walls on both sides: a ball balanced on a ball rolls off it, which is not what this is about.
        for (const float x : {-44.0f, 44.0f})
            add_box(s.world, x < 0 ? "left" : "right", {x, kGround + 150}, {16, 300}, BodyType::Static, false);
        Entity light = add_soft(s.world, "light", {0, kGround + 33});
        Entity heavy = add_soft(s.world, "heavy", {0, kGround + 100});
        s.world.get<SoftBody2D>(heavy)->density = density;
        float fastest = 0.0f;
        for (int i = 0; i < 600; ++i) {
            s.run(1);
            REQUIRE(all_finite(s, light));
            REQUIRE(all_finite(s, heavy));
            if (i >= 480)
                for (const Entity e : {light, heavy})
                    for (const Vec2& v : s.world.get<SoftBody2D>(e)->rt.velocities)
                        fastest = std::max(fastest, length(v));
        }
        CHECK(fastest < 30.0f);
        CHECK(lowest(s, light).y > kGround - 2.0f);
        CHECK(lowest(s, heavy).y > kGround - 2.0f);
    }
}

TEST_CASE("soft2d: a box resting on a jelly falls asleep with it, and wakes with it") {
    Sim s;
    add_ground(s.world);
    Entity jelly = add_soft(s.world, "jelly", {0, kGround + 65}, 64.0f);
    s.run(60);
    Entity box = add_box(s.world, "box", {0, kGround + 140}, {32, 12}, BodyType::Dynamic);
    s.run(600);
    REQUIRE(pos_of(s, box).y > kGround + 100.0f);  // still on top of it
    REQUIRE_FALSE(s.awake(jelly));
    REQUIRE_FALSE(s.awake(box));
    const Vec3 rest = pos_of(s, box);
    s.run(120);
    CHECK_FALSE(s.awake(jelly));
    CHECK_FALSE(s.awake(box));
    CHECK(pos_of(s, box).y == rest.y);

    SUBCASE("the jelly is pushed") {
        s.physics.apply_impulse(s.world, jelly, {200, 100, 0});
        s.run(2);
        CHECK(s.awake(box));
    }
    SUBCASE("the jelly goes away") {
        s.world.destroy(jelly);
        s.run(60);
        CHECK(pos_of(s, box).y < rest.y - 20.0f);
    }
    SUBCASE("the box is pushed") {
        s.physics.set_velocity(s.world, box, {0, 200, 0});
        s.run(2);
        CHECK(s.awake(jelly));
    }
}

TEST_CASE("soft2d: far from the world's centre a soft body rests, sleeps and stays on its floor") {
    for (const float x : {20000.0f, 100000.0f}) {
        for (const SoftBody2DPreset preset : {SoftBody2DPreset::Jelly, SoftBody2DPreset::Slime}) {
            CAPTURE(x);
            CAPTURE(static_cast<int>(preset));
            Sim s;
            add_box(s.world, "floor", {x, kGround - 20}, {600, 40}, BodyType::Static, false);
            Entity body = add_soft(s.world, "body", {x, kGround + 60}, 32.0f, preset);
            s.run(900);
            CHECK(lowest(s, body).y > kGround - 2.0f);
            CHECK_FALSE(s.awake(body));
        }
    }
}

TEST_CASE("physics replay: soft bodies give the same hash twice") {
    const std::uint64_t first = soft_replay();
    std::printf("FA_PHYSICS_SOFT_REPLAY_HASH %s\n", state_hash_hex(first).c_str());
    CHECK(first == soft_replay());
}
