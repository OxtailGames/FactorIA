// Private: the soft bodies of the 2D physics (SoftBody2D, fa/scene/soft_body2d.h). Physics2D owns one Soft2D and runs it
// inside its fixed step, after b2World_Step: a position based solver of the points of every body (sides, area, shape
// matching) against the Box2D shapes around it and against each other. A dynamic body and the points that touch it get
// equal and opposite impulses, unless the world holds the body, which is then a wall to the points.
//
// Determinism: bodies in creation order, points by index, what a Box2D query returns sorted by entity and position before
// it is solved, ordered maps only, fa::det for every angle.
#pragma once

#include <cstdint>
#include <functional>
#include <map>
#include <optional>
#include <set>
#include <utility>
#include <vector>

#include "box2d/box2d.h"
#include "fa/physics/physics.h"
#include "fa/scene/soft_body2d.h"

namespace fa::detail {

// What Physics2D knows about one of its shapes.
struct Soft2DShapeInfo {
    Entity entity;
    bool trigger = false;
    bool oneWay = false;
    std::uint8_t seams = 0;  // tile box sides that lie against another tilemap: 1=-x, 2=+x, 4=+y, 8=-y
};
using Soft2DShapeLookup = std::function<bool(b2ShapeId, Soft2DShapeInfo&)>;

class StateHasher;

class Soft2D {
public:
    void reset();
    // What it carries from one step to the next beside the components (physics2d_snapshot.cpp).
    void hash_state(StateHasher& out) const;
    bool has(Entity e) const { return recs_.count(e.bits()) != 0; }

    // Matches the bodies to the components (build, teleport, velocity writes, removal). Does not simulate. Costs nothing
    // in a world that has no SoftBody2D.
    void sync(World& world, float ppm);
    void step(World& world, b2WorldId physicsWorld, const Soft2DShapeLookup& lookup, float ppm, float dt);
    void origin_shifted();

    void apply_impulse(World& world, Entity e, Vec3 impulse, float ppm);
    void apply_force(World& world, Entity e, Vec3 force, float ppm);
    void set_velocity(World& world, Entity e, Vec3 velocity);

    // The soft body `e` touches something in direction `dir` (a unit vector).
    bool is_touching(Entity e, Vec2 dir) const;
    // Some soft body touches the entity `other` on the side of `other` that faces -dir, i.e. `other` rests on it.
    bool touched_from(Entity other, Vec2 dir) const;

    std::optional<RaycastHit> raycast(const World& world, Vec2 from, Vec2 to, const RaycastOptions& opt) const;
    void raycast_all(const World& world, Vec2 from, Vec2 to, const RaycastOptions& opt,
                     std::vector<RaycastHit>& out) const;
    std::optional<RaycastHit> shape_cast(const World& world, const CastShape& shape, Vec2 from, Vec2 to,
                                         const RaycastOptions& opt) const;
    void overlap_circle(const World& world, Vec2 center, float radius, std::int32_t mask,
                        std::vector<std::uint64_t>& out) const;
    void overlap_box(const World& world, Rect box, std::int32_t mask, std::vector<std::uint64_t>& out) const;

    void debug_state(const World& world, Json& out) const;
    void debug_shapes(const World& world, std::vector<Physics::DebugShape>& out) const;

private:
    struct Contact {
        Entity other;
        Vec2 normal;  // from the other to this body
        Vec2 point;
        float speed = 0.0f;  // approach speed, world units per second
    };
    struct Rec {
        Entity e;
        std::uint64_t seen = 0;
        std::vector<Contact> contacts;  // of the last step the body was awake in
        Vec2 force{};                   // apply_force until the next step
        std::uint64_t sleepSignature = 0;
        bool signatureDirty = false;
        std::set<std::uint64_t> oneWayHeld;  // one-way shapes the body stood on in the last step
        std::vector<b2BodyId> touchedBodies;
        std::vector<b2BodyId> resting;  // dynamic bodies put to sleep with this one
        std::vector<Vec2> ground;       // directions it cannot be moved in: the world is behind it that way
    };
    struct Touch {
        bool trigger = false;
        int missing = 0;
    };
    struct Frame;  // one body during a step (soft2d.cpp)
    struct RigidContact;

    void remove(World& world, std::uint64_t key);
    void wake_partners(World& world, std::uint64_t key) const;
    void warn_clamped(const World& world, Entity e);
    void wake_bodies(const Rec& rec) const;
    const SoftBody2D* queryable(const World& world, const Rec& rec, std::int32_t mask, Entity ignore) const;

    std::map<std::uint64_t, Rec> recs_;
    std::vector<std::uint64_t> order_;                                  // creation order
    std::map<std::pair<std::uint64_t, std::uint64_t>, Touch> touches_;  // (soft body, what it touches)
    std::set<std::uint64_t> warned_, clamped_;
    std::uint64_t stamp_ = 0;
};

}  // namespace fa::detail
