// What Physics2D keeps between two steps, around the Box2D world (b2_image.h).
#include "b2_image.h"
#include "physics_snapshot.h"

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

void Physics2D::capture(Image& out) {
    ordered_ = true;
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

bool Physics2D::restore(const Image& img) {
    if (img.box2d.bytes.empty()) {
        reset();  // there was no world yet
    } else {
        if (B2_IS_NULL(world_) || !b2_image_restore(world_, img.box2d)) return false;
        world_ = img.box2d.id;
    }
    ordered_ = true;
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
    return true;
}

}  // namespace fa::detail

namespace fa {

std::shared_ptr<PhysicsSnapshotAccess::Image2D> PhysicsSnapshotAccess::make_image() {
    return std::make_shared<Image2D>();
}

void PhysicsSnapshotAccess::capture(Physics& physics, Image2D& out) { backend2d(physics).capture(out); }

bool PhysicsSnapshotAccess::restore(Physics& physics, const Image2D& image) {
    return backend2d(physics).restore(image);
}

std::size_t PhysicsSnapshotAccess::box2d_bytes(const Image2D& image) { return image.box2d.bytes.size(); }

}  // namespace fa
