// What Physics2D keeps between two steps, around the Box2D world (b2_image.h): the snapshot's 2D half.
#include <algorithm>
#include <format>

#include "b2_image.h"
#include "physics_internal.h"
#include "state_hash.h"

namespace fa::detail {

struct Physics2D::Image {
    B2WorldImage box2d;
    const World* lastWorld = nullptr;
    b2BodyId ground = b2_nullBodyId;
    std::unordered_map<std::uint64_t, JointRec> joints;
    std::unordered_set<std::uint64_t> jointWarned;
    std::unordered_map<std::uint64_t, Body> bodies;
    std::unordered_map<std::uint64_t, TileBody> tiles;
    std::unordered_map<std::uint64_t, TileNote> tileShapeNoted, tileNoBody;
    std::uint64_t seamSig = 0;
    bool seamsInUse = false;
    std::unordered_map<std::uint64_t, ShapeInfo> shapes;
    std::vector<std::uint64_t> deadNow, deadPrev;
    std::uint64_t stepCounter = 0;
    Soft2D soft;
    Vec2 lastGravity;
    std::vector<Entity> order;
};

Physics2D::Image* Physics2D::make_image() { return new Image(); }
void Physics2D::delete_image(Image* image) { delete image; }
const World* Physics2D::image_world(const Image& image) { return image.lastWorld; }

std::size_t Physics2D::image_bytes(const Image& img) {
    std::size_t total = sizeof(Image) + img.box2d.bytes.size();
    total += img.joints.size() * sizeof(JointRec) + img.bodies.size() * sizeof(Body);
    for (const auto& [key, b] : img.bodies) total += b.shapes.size() * sizeof(LocalShape);
    for (const auto& [key, tb] : img.tiles)
        total += sizeof(TileBody) + tb.boxes.size() * sizeof(TileBody::Box) +
                 (tb.boxAt.size() + tb.freeBoxes.size()) * sizeof(std::uint32_t) + tb.solid.size() * sizeof(int) +
                 tb.shapedCount * sizeof(TileBody::ShapedPiece);
    total += img.shapes.size() * sizeof(ShapeInfo) +
             (img.deadNow.size() + img.deadPrev.size()) * sizeof(std::uint64_t) + img.order.size() * sizeof(Entity);
    return total;
}

void Physics2D::capture(Image& out) {
    if (B2_IS_NON_NULL(world_)) {
        b2_image_capture(world_, out.box2d);
    } else {
        out.box2d.id = b2_nullWorldId;
        out.box2d.bytes.clear();
    }
    out.lastWorld = lastWorld_;
    out.ground = ground_;
    out.joints = joints_;
    out.jointWarned = jointWarned_;
    out.bodies = bodies_;
    out.tiles = tiles_;
    out.tileShapeNoted = tileShapeNoted_;
    out.tileNoBody = tileNoBody_;
    out.seamSig = seamSig_;
    out.seamsInUse = seamsInUse_;
    out.shapes = shapes_;
    out.deadNow = deadNow_;
    out.deadPrev = deadPrev_;
    out.stepCounter = stepCounter_;
    out.soft = soft_;
    out.lastGravity = lastGravity_;
    out.order = order_;
}

Result<void> Physics2D::can_restore(const Image& img) {
    if (img.box2d.bytes.empty()) return {};
    // After a reset there is no world to write into: a new one takes the first free slot. It is made to be asked and
    // destroyed again, restore() makes its own.
    const bool made = B2_IS_NULL(world_);
    const b2WorldId into = made ? make_box2d_world() : world_;
    const B2Restore possible = b2_image_check(into, img.box2d);
    const int slot = into.index1;
    if (made && B2_IS_NON_NULL(into)) b2DestroyWorld(into);
    if (possible == B2Restore::Done) return {};
    if (possible == B2Restore::OtherSlot)
        return make_error("physics restore: the 2D world is now in " +
                              std::format("slot {}, the image was taken in slot {}", slot, img.box2d.id.index1) +
                              " (the physics was reset and another Box2D world took its place)",
                          "capture a new image after a reset");
    if (possible == B2Restore::OtherWorkers)
        return make_error("physics restore: the 2D world has another number of workers than the captured one",
                          "capture a new image with this world");
    return make_error("physics restore: there is no 2D world to restore into",
                      "Box2D has no free world slot: destroy a Physics that is not used");
}

Result<void> Physics2D::restore(const Image& img) {
    if (img.box2d.bytes.empty()) {
        reset();  // there was no world yet
    } else {
        if (Result<void> ok = can_restore(img); !ok) return ok;
        const b2WorldId into = B2_IS_NULL(world_) ? make_box2d_world() : world_;
        b2_image_restore(into, img.box2d);
        world_ = img.box2d.id;
        inited_ = true;
    }
    lastWorld_ = img.lastWorld;
    ground_ = img.ground;
    joints_ = img.joints;
    jointWarned_ = img.jointWarned;
    bodies_ = img.bodies;
    tiles_ = img.tiles;
    tileShapeNoted_ = img.tileShapeNoted;
    tileNoBody_ = img.tileNoBody;
    seamSig_ = img.seamSig;
    seamsInUse_ = img.seamsInUse;
    shapes_ = img.shapes;
    deadNow_ = img.deadNow;
    deadPrev_ = img.deadPrev;
    stepCounter_ = img.stepCounter;
    soft_ = img.soft;
    lastGravity_ = img.lastGravity;
    order_ = img.order;
    return {};
}

void Soft2D::hash_state(StateHasher& out) const {
    const auto bodies = [&](const std::vector<b2BodyId>& list) {
        out.add(list.size());
        for (const b2BodyId b : list) out.add(b.index1, b.generation);
    };
    for (const auto& [key, rec] : recs_) {
        out.part("2d soft body (entity " + std::to_string(rec.e.index) + ")");
        out.add(rec.seen, rec.force, rec.sleepSignature, rec.signatureDirty);
        out.add(rec.contacts.size());
        for (const Contact& c : rec.contacts) out.add(c.other, c.normal, c.point, c.speed);
        out.add(rec.oneWayHeld.size());
        for (const std::uint64_t shape : rec.oneWayHeld) out.add(shape);
        bodies(rec.touchedBodies);
        bodies(rec.resting);
        out.add(rec.ground.size());
        for (const Vec2 dir : rec.ground) out.add(dir);
    }
    if (recs_.empty() && touches_.empty()) return;
    out.part("2d soft bodies");
    out.add(stamp_, order_.size(), touches_.size());
    for (const std::uint64_t key : order_) out.add(key);
    for (const auto& [pair, touch] : touches_) out.add(pair.first, pair.second, touch.trigger, touch.missing);
}

void Physics2D::hash_state(StateHasher& out) {
    const auto shape = [&](b2ShapeId s) { out.add(s.index1, s.generation); };
    const auto point = [&](b2Vec2 v) { out.add(v.x, v.y); };
    const auto in_order = [](const auto& map) {
        std::vector<std::uint64_t> keys;
        for (const auto& entry : map) keys.push_back(entry.first);
        std::sort(keys.begin(), keys.end());
        return keys;
    };
    const auto box_body = [&](b2BodyId body) {
        const b2Transform xf = b2Body_GetTransform(body);
        point(xf.p);
        out.add(xf.q.c, xf.q.s);
        point(b2Body_GetLinearVelocity(body));
        out.add(b2Body_GetAngularVelocity(body), b2Body_IsAwake(body), b2Body_IsEnabled(body));
        std::vector<b2ContactData> contacts(std::size_t(std::max(b2Body_GetContactCapacity(body), 0)));
        const int n = b2Body_GetContactData(body, contacts.data(), int(contacts.size()));
        out.add(n);
        for (int i = 0; i < n; ++i) {
            const b2ContactData& c = contacts[std::size_t(i)];
            shape(c.shapeIdA);
            shape(c.shapeIdB);
            point(c.manifold.normal);
            out.add(c.manifold.pointCount);
            for (int k = 0; k < c.manifold.pointCount; ++k) {
                const b2ManifoldPoint& m = c.manifold.points[k];
                point(m.point);
                out.add(m.separation, m.normalImpulse, m.tangentImpulse, m.id);
            }
        }
    };

    out.part("2d world");
    out.add(B2_IS_NON_NULL(world_), stepCounter_, lastGravity_, seamSig_, seamsInUse_, order_.size());
    for (const Entity e : order_) out.add(e);
    if (B2_IS_NON_NULL(world_)) {
        const b2Counters c = b2World_GetCounters(world_);
        out.add(c.bodyCount, c.shapeCount, c.contactCount, c.jointCount, c.islandCount);
        const b2Vec2 g = b2World_GetGravity(world_);
        point(g);
    }
    for (const std::uint64_t key : in_order(bodies_)) {
        const Body& b = bodies_.find(key)->second;
        out.part("2d body " + b.id + " (entity " + std::to_string(b.e.index) + ")");
        out.add(b.hash, b.type, b.hasRigid, b.enabled, b.lastPos, b.lastRotZ, b.lastVel, b.lastAngVel, b.contAngle);
        out.add(b.seen, b.carrier);
        point(b.carryVel);
        point(b.lastB2Pos);
        out.add(b.lastB2Angle);
        if (B2_IS_NON_NULL(b.body)) box_body(b.body);
    }
    for (const std::uint64_t key : in_order(tiles_)) {
        const TileBody& tb = tiles_.find(key)->second;
        out.part("2d tile map " + tb.id + " (entity " + std::to_string(tb.e.index) + ")");
        out.add(tb.hash, tb.seen, tb.shape_count(), tb.pos, tb.rotZ, tb.active);
        for (const TileBody::Box& box : tb.boxes) out.add(box.alive, box.c0, box.c1, box.r0, box.r1, box.seams);
    }
    for (const std::uint64_t key : in_order(joints_)) {
        const JointRec& j = joints_.find(key)->second;
        out.part("2d joint of entity " + std::to_string(Entity::from_bits(key).index));
        out.add(j.shape, j.tuning, j.type, j.referenceAngle, j.restLength, j.seen);
        if (B2_IS_NON_NULL(j.joint) && b2Joint_IsValid(j.joint)) {
            point(b2Joint_GetConstraintForce(j.joint));
            out.add(b2Joint_GetConstraintTorque(j.joint));
        }
    }
    soft_.hash_state(out);
    out.part("2d events");
    out.add(deadNow_.size(), deadPrev_.size(), jointWarned_.size(), shapes_.size());
    for (const std::uint64_t k : deadNow_) out.add(k);
    for (const std::uint64_t k : deadPrev_) out.add(k);
    for (const std::uint64_t k : in_order(shapes_)) {
        const ShapeInfo& info = shapes_.find(k)->second;
        out.add(k, info.entity, info.trigger, info.oneWay, info.seams);
    }
    if (B2_IS_NON_NULL(world_)) {
        const b2ContactEvents contacts = b2World_GetContactEvents(world_);
        out.add(contacts.beginCount, contacts.endCount, contacts.hitCount);
        for (int i = 0; i < contacts.beginCount; ++i)
            shape(contacts.beginEvents[i].shapeIdA), shape(contacts.beginEvents[i].shapeIdB);
        for (int i = 0; i < contacts.hitCount; ++i) out.add(contacts.hitEvents[i].approachSpeed);
        const b2SensorEvents sensors = b2World_GetSensorEvents(world_);
        out.add(sensors.beginCount, sensors.endCount);
    }
}

}  // namespace fa::detail
