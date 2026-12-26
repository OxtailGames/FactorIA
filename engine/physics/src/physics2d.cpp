// 2D physics on top of Box2D v3.
#include <algorithm>
#include <array>
#include <cmath>
#include <cstring>
#include <functional>
#include <span>

#include "fa/core/log.h"
#include "fa/scene/networked.h"
#include "fa/scene/tilemap.h"
#include "physics_internal.h"

namespace fa::detail {

namespace {

struct Hasher {
    std::uint64_t h = 1469598103934665603ull;
    void bytes(const void* p, std::size_t n) {
        const auto* b = static_cast<const unsigned char*>(p);
        for (std::size_t i = 0; i < n; ++i) {
            h ^= b[i];
            h *= 1099511628211ull;
        }
    }
    template <class T>
    void add(const T& v) {
        bytes(&v, sizeof(T));
    }
    void add(float v) {
        if (v == 0.0f) v = 0.0f;
        bytes(&v, sizeof v);
    }  // -0 == +0
};

float wrap_pi(float a) {
    while (a > kPi) a -= kTau;
    while (a < -kPi) a += kTau;
    return a;
}
float wrap_deg(float a) {
    while (a > 180.0f) a -= 360.0f;
    while (a < -180.0f) a += 360.0f;
    return a;
}

constexpr float kMinHalf = 0.005f;  // meters; Box2D dislikes degenerate polygons

// World scale is read back from the world matrix, so it carries float noise: a rotating body flips between 1 and
// 0.99999994. That must not look like a scale change, because a changed hash rebuilds the body (a brand-new, awake
// body with fresh contacts: endless begin/end events, and a resting body that never falls asleep).
std::int64_t scale_key(float s) { return std::llround(double(s) * 1e4); }

// What makes a different Joint2D: the joint is rebuilt when it changes (the bodies themselves included, a rebuilt body loses
// its joints). origin_shifted recomputes it for the joints pinned to the world, whose connectedAnchor moved with the origin.
std::uint64_t joint_shape_hash(const Joint2D& j, const WorldPose& poseA, const WorldPose& poseB, b2BodyId bodyA,
                               b2BodyId bodyB) {
    Hasher sh;
    sh.add(j.type);
    sh.add(j.connected.bits());
    sh.add(j.collideConnected);
    sh.add(j.anchor.x);
    sh.add(j.anchor.y);
    sh.add(j.connectedAnchor.x);
    sh.add(j.connectedAnchor.y);
    sh.add(j.axis.x);
    sh.add(j.axis.y);
    sh.add(scale_key(poseA.scale.x));
    sh.add(scale_key(poseA.scale.y));
    sh.add(scale_key(poseB.scale.x));
    sh.add(scale_key(poseB.scale.y));
    sh.add(bodyA.index1);
    sh.add(bodyA.generation);
    sh.add(bodyB.index1);
    sh.add(bodyB.generation);
    return sh.h;
}

std::uint64_t hash_collider(const RigidBody2D* rb, const Collider2D* col, const WorldPose& pose) {
    Hasher h;
    h.add(rb != nullptr);
    if (rb) {
        h.add(rb->type);
        h.add(rb->gravityScale);
        h.add(rb->linearDamping);
        h.add(rb->angularDamping);
        h.add(rb->fixedRotation);
        h.add(rb->bullet);
    }
    h.add(col != nullptr);
    if (col) {
        h.add(col->shape);
        h.add(col->size.x);
        h.add(col->size.y);
        h.add(col->radius);
        h.add(col->offset.x);
        h.add(col->offset.y);
        h.add(col->isTrigger);
        h.add(col->friction);
        h.add(col->restitution);
        h.add(col->density);
        h.add(col->oneWay);
        h.add(col->layer);
        h.add(col->mask);
        h.add(scale_key(pose.scale.x));
        h.add(scale_key(pose.scale.y));
    }
    return h.h;
}

std::vector<int> read_solid(const Tilemap& tm) {
    std::vector<int> s;
    if (tm.solidTiles.is_array())
        for (const Json& j : tm.solidTiles)
            if (j.is_number()) s.push_back(int(j.get<double>()));
    std::sort(s.begin(), s.end());
    return s;
}

// Hash of a JSON value (numbers as doubles): tileShapes is a small tree of arrays, objects and numbers.
void hash_json(Hasher& h, const Json& j) {
    h.add(int(j.type()));
    if (j.is_number()) {
        h.add(j.get<double>());
    } else if (j.is_string()) {
        const std::string& str = j.get_ref<const std::string&>();
        h.bytes(str.data(), str.size());
    } else if (j.is_array() || j.is_object()) {
        h.add(j.size());
        for (auto it = j.begin(); it != j.end(); ++it) {
            if (j.is_object()) h.bytes(it.key().data(), it.key().size());
            hash_json(h, *it);
        }
    }
}

// Nothing (0) when the map lists no tile shapes, so the common map reads nothing here.
std::uint64_t hash_tile_shapes(const Tilemap& tm) {
    if (!tm.tileShapes.is_array() || tm.tileShapes.empty()) return 0;
    Hasher h;
    hash_json(h, tm.tileShapes);
    return h.h;
}

// What forces a whole-body rebuild: everything about a Tilemap's collision except which tile is where.
std::uint64_t hash_tilemap_layout(const Tilemap& tm, const TilemapSize& size, const WorldPose& pose) {
    Hasher h;
    h.add(size.width);
    h.add(size.height);
    h.add(tm.tileSize.x);
    h.add(tm.tileSize.y);
    h.add(int(tm.projection));
    h.add(tilemap_ground_height(tm));  // the diamonds of an isometric map are not boxes
    h.add(scale_key(pose.scale.x));
    h.add(scale_key(pose.scale.y));
    if (tm.solidTiles.is_array())
        for (const Json& j : tm.solidTiles)
            if (j.is_number()) h.add(tile_index(int(j.get<double>())));
    h.add(hash_tile_shapes(tm));  // the shapes themselves, their tileSize and the scale decide where the pieces lie
    return h.h;
}

// Flip / rotate flags do not change the collision, so only the tile index counts.
bool is_solid_index(const std::vector<int>& solid, int t) {
    return t >= 0 && std::binary_search(solid.begin(), solid.end(), t);
}

b2BodyType to_b2(BodyType t) {
    switch (t) {
        case BodyType::Static: return b2_staticBody;
        case BodyType::Kinematic: return b2_kinematicBody;
        default: return b2_dynamicBody;
    }
}

const char* type_name(BodyType t) {
    switch (t) {
        case BodyType::Static: return "static";
        case BodyType::Kinematic: return "kinematic";
        default: return "dynamic";
    }
}

// Call after b2Body_SetTransform. Box2D leaves a sleeping body asleep when it is moved, and wakes nothing around
// it. A teleport changes what bodies rest on, so a sleeping body would hover where it was put (frozen gravity,
// frozen contacts: isGrounded() keeps answering with the ground it left), and a body asleep on a platform that
// was moved away would stay up in the air. Wake the body (a no-op for static bodies) and every body touching it;
// waking one body wakes its whole island, so piles follow. The first step afterwards refreshes the contacts.
void wake_after_teleport(b2BodyId body) {
    b2Body_SetAwake(body, true);
    const int cap = b2Body_GetContactCapacity(body);
    if (cap <= 0) return;
    std::vector<b2ContactData> contacts(static_cast<std::size_t>(cap));
    const int n = b2Body_GetContactData(body, contacts.data(), cap);
    for (int i = 0; i < n; ++i) {
        const b2ContactData& c = contacts[static_cast<std::size_t>(i)];
        const b2BodyId a = b2Shape_GetBody(c.shapeIdA), b = b2Shape_GetBody(c.shapeIdB);
        b2Body_SetAwake(B2_ID_EQUALS(a, body) ? b : a, true);
    }
}

}  // namespace

Physics2D::~Physics2D() { shutdown(); }

void Physics2D::init(const PhysicsSettings& s) {
    settings_ = s;
    reset();
    inited_ = true;
}

void Physics2D::shutdown() {
    if (B2_IS_NON_NULL(world_)) b2DestroyWorld(world_);
    world_ = b2_nullWorldId;
    ground_ = b2_nullBodyId;
    joints_.clear();
    jointWarned_.clear();
    bodies_.clear();
    tiles_.clear();
    shapes_.clear();
    deadNow_.clear();
    deadPrev_.clear();
    order_.clear();
    soft_.reset();
    lastWorld_ = nullptr;
    lastGravity_ = {1e30f, 1e30f};
    seamSig_ = 0;
    seamsInUse_ = false;
    inited_ = false;
}

void Physics2D::reset() {
    if (B2_IS_NON_NULL(world_)) b2DestroyWorld(world_);
    world_ = b2_nullWorldId;
    ground_ = b2_nullBodyId;
    joints_.clear();
    jointWarned_.clear();
    bodies_.clear();
    tiles_.clear();
    shapes_.clear();
    deadNow_.clear();
    deadPrev_.clear();
    order_.clear();
    soft_.reset();
    lastWorld_ = nullptr;
    lastGravity_ = {1e30f, 1e30f};
    seamSig_ = 0;
    seamsInUse_ = false;
}

void Physics2D::ensure_world(World& world) {
    if (!inited_) {
        inited_ = true;
    }
    if (lastWorld_ != &world || B2_IS_NULL(world_)) {
        reset();
        lastWorld_ = &world;
        world_ = make_box2d_world();
    }
}

b2WorldId Physics2D::make_box2d_world() {
    b2WorldDef wd = b2DefaultWorldDef();
    wd.gravity = {0.0f, -9.8f};
    wd.hitEventThreshold = 0.05f;
    // Box2D's tasks run as jobs on big steps (B2JobTasks); the one-way pre-solve callback below only reads, so it may
    // run on any of them. The worker count is a constant, not the pool's size: see B2JobTasks.
    wd.workerCount = B2JobTasks::kWorkers;
    wd.enqueueTask = &B2JobTasks::enqueue;
    wd.finishTask = &B2JobTasks::finish;
    wd.userTaskContext = &tasks_;
    const b2WorldId made = b2CreateWorld(&wd);
    // (null when every world slot of Box2D is taken)
    if (B2_IS_NON_NULL(made)) b2World_SetPreSolveCallback(made, &Physics2D::pre_solve, this);
    return made;
}

void Physics2D::register_shape(b2ShapeId s, Entity e, bool trigger, bool oneWay, std::vector<std::uint64_t>* keys) {
    shapes_[shape_key(s)] = ShapeInfo{e.bits(), trigger, oneWay};
    if (keys) keys->push_back(shape_key(s));
}

Entity Physics2D::entity_of(b2ShapeId s, bool* trigger) const {
    auto it = shapes_.find(shape_key(s));
    if (it == shapes_.end()) return kNullEntity;
    if (trigger) *trigger = it->second.trigger;
    return Entity::from_bits(it->second.entity);
}

Entity Physics2D::entity_of_alive(const World& world, b2ShapeId s, bool* trigger) const {
    Entity e = entity_of(s, trigger);
    return (!e.is_null() && live(world, e)) ? e : kNullEntity;
}

void Physics2D::destroy_body(Body& b) {
    if (B2_IS_NON_NULL(b.body) && b2Body_IsValid(b.body)) {
        int n = b2Body_GetShapeCount(b.body);
        std::vector<b2ShapeId> ids(std::size_t(std::max(n, 0)));
        n = b2Body_GetShapes(b.body, ids.data(), n);
        for (int i = 0; i < n; ++i) deadNow_.push_back(shape_key(ids[std::size_t(i)]));
        b2DestroyBody(b.body);
    }
    b.body = b2_nullBodyId;
}

void Physics2D::destroy_tile_body(std::uint64_t key) {
    auto it = tiles_.find(key);
    if (it == tiles_.end()) return;
    for (const TileBody::Box& box : it->second.boxes)
        if (box.alive) deadNow_.push_back(box.key);
    for (const auto& [cell, sc] : it->second.shapedCells)
        for (const TileBody::ShapedPiece& sp : sc.pieces) deadNow_.push_back(sp.key);
    if (B2_IS_NON_NULL(it->second.body) && b2Body_IsValid(it->second.body)) b2DestroyBody(it->second.body);
    tiles_.erase(it);
}

void Physics2D::build_body(World& world, Body& b, RigidBody2D* rb, Collider2D* col, const WorldPose& pose) {
    const float inv = 1.0f / settings_.pixelsPerMeter;
    b.type = rb ? rb->type : BodyType::Static;
    // On a bone (BoneAttachment) the animation places it, and a replica the server does: a dynamic body follows as a
    // kinematic one and keeps no speed.
    const bool held = world.bone_frame(b.e) != nullptr || network_placed(world, b.e);
    if (held && b.type == BodyType::Dynamic) b.type = BodyType::Kinematic;
    b.hasRigid = rb != nullptr;
    b2BodyDef bd = b2DefaultBodyDef();
    bd.type = to_b2(b.type);
    bd.position = {pose.position.x * inv, pose.position.y * inv};
    bd.rotation = b2MakeRot(radians(pose.rotZ));
    if (rb && b.type != BodyType::Static && !held) {
        bd.linearVelocity = {rb->velocity.x * inv, rb->velocity.y * inv};
        bd.angularVelocity = radians(rb->angularVelocity);
        bd.linearDamping = rb->linearDamping;
        bd.angularDamping = rb->angularDamping;
        bd.gravityScale = rb->gravityScale;
        bd.fixedRotation = rb->fixedRotation;
        bd.isBullet = rb->bullet;
    }
    b.body = b2CreateBody(world_, &bd);
    b.contAngle = radians(pose.rotZ);
    b.lastB2Pos = bd.position;
    b.lastB2Angle = b.contAngle;
    b.lastPos = pose.position;
    b.lastRotZ = pose.rotZ;
    b.lastVel = rb ? rb->velocity : Vec2{};
    b.lastAngVel = rb ? rb->angularVelocity : 0.0f;
    b.shapes.clear();

    if (col) {
        b2ShapeDef sd = b2DefaultShapeDef();
        sd.density = std::max(col->density, 0.0f);
        sd.material.friction = std::max(col->friction, 0.0f);
        sd.material.restitution = std::max(col->restitution, 0.0f);
        sd.filter.categoryBits = category_bits(col->layer);
        sd.filter.maskBits = mask_bits(col->mask);
        sd.isSensor = col->isTrigger;
        sd.enableSensorEvents = true;
        sd.enableContactEvents = true;
        sd.enableHitEvents = true;
        sd.enablePreSolveEvents = col->oneWay && !col->isTrigger;
        const float sx = std::fabs(pose.scale.x), sy = std::fabs(pose.scale.y);
        b2Vec2 off{col->offset.x * pose.scale.x * inv, col->offset.y * pose.scale.y * inv};
        LocalShape ls;
        ls.offset = {off.x, off.y};
        ls.trigger = col->isTrigger;
        b2ShapeId sid = b2_nullShapeId;
        switch (col->shape) {
            case ColliderShape::Box: {
                float hx = std::max(col->size.x * sx * 0.5f * inv, kMinHalf);
                float hy = std::max(col->size.y * sy * 0.5f * inv, kMinHalf);
                b2Polygon poly = b2MakeOffsetBox(hx, hy, off, b2MakeRot(0.0f));
                sid = b2CreatePolygonShape(b.body, &sd, &poly);
                ls.kind = LocalShape::Box;
                ls.half = {hx, hy};
                break;
            }
            case ColliderShape::Circle: {
                float r = std::max(col->radius * std::max(sx, sy) * inv, kMinHalf);
                b2Circle c{off, r};
                sid = b2CreateCircleShape(b.body, &sd, &c);
                ls.kind = LocalShape::Circle;
                ls.half = {r, r};
                break;
            }
            case ColliderShape::Capsule: {
                float w = std::max(col->size.x * sx * inv, 2 * kMinHalf);
                float hgt = std::max(col->size.y * sy * inv, 2 * kMinHalf);
                float r = w * 0.5f;
                if (hgt <= w) {
                    b2Circle c{off, hgt * 0.5f};
                    sid = b2CreateCircleShape(b.body, &sd, &c);
                    ls.kind = LocalShape::Circle;
                    ls.half = {hgt * 0.5f, hgt * 0.5f};
                } else {
                    float a = hgt * 0.5f - r;
                    b2Capsule cap{{off.x, off.y - a}, {off.x, off.y + a}, r};
                    sid = b2CreateCapsuleShape(b.body, &sd, &cap);
                    ls.kind = LocalShape::Capsule;
                    ls.half = {r, a};
                }
                break;
            }
        }
        register_shape(sid, b.e, col->isTrigger, col->oneWay && !col->isTrigger);
        b.shapes.push_back(ls);
    }
    if (b.type == BodyType::Dynamic && b2Body_GetMass(b.body) <= 0.0f) {
        // Shapeless / zero-density dynamic body: give it unit mass so gravity and impulses work.
        b2MassData md{};
        md.mass = 1.0f;
        md.rotationalInertia = 1.0f;
        b2Body_SetMassData(b.body, md);
    }
}

void Physics2D::sync_entity(World& world, Entity e, RigidBody2D* rb, Collider2D* col) {
    const float inv = 1.0f / settings_.pixelsPerMeter;
    const std::uint64_t key = e.bits();
    WorldPose pose = world_pose(world, e);
    std::uint64_t hash = hash_collider(rb, col, pose);
    const bool held = world.bone_frame(e) != nullptr || network_placed(world, e);
    if (held && rb && rb->type == BodyType::Dynamic) hash = ~hash;  // another body while it is placed from outside
    auto it = bodies_.find(key);
    if (it != bodies_.end() && (it->second.hash != hash || it->second.id != world.id_of(e))) {
        destroy_body(it->second);
        bodies_.erase(it);
        it = bodies_.end();
    }
    if (it == bodies_.end()) {
        Body nb;
        nb.e = e;
        nb.id = world.id_of(e);
        nb.hash = hash;
        it = bodies_.emplace(key, std::move(nb)).first;
        build_body(world, it->second, rb, col, pose);
    }
    Body& b = it->second;
    b.seen = stepCounter_;

    const bool active = world.active_in_hierarchy(e);
    if (active != b.enabled) {
        if (active)
            b2Body_Enable(b.body);
        else
            b2Body_Disable(b.body);
        b.enabled = active;
    }
    if (!active) return;

    // Gameplay moved the Transform since our last writeback -> teleport.
    const float eps = 1e-3f;
    auto far = [&](float a, float c) { return std::fabs(a - c) > eps + 1e-6f * std::fabs(a); };
    if (far(pose.position.x, b.lastPos.x) || far(pose.position.y, b.lastPos.y) ||
        std::fabs(wrap_deg(pose.rotZ - b.lastRotZ)) > eps) {
        float newAngle = b.contAngle + radians(wrap_deg(pose.rotZ - b.lastRotZ));
        b2Vec2 p{pose.position.x * inv, pose.position.y * inv};
        b2Body_SetTransform(b.body, p, b2MakeRot(newAngle));
        wake_after_teleport(b.body);
        b.contAngle = newAngle;
        b.lastB2Pos = p;
        b.lastB2Angle = newAngle;
        b.lastPos = pose.position;
        b.lastRotZ = pose.rotZ;
    }
    if (rb && !held) push_state(world, e, b, rb);
    if (b.type != BodyType::Static) order_.push_back(e);
}

void Physics2D::push_state(World&, Entity, Body& b, RigidBody2D* rb) {
    if (b.type == BodyType::Static) return;
    const float inv = 1.0f / settings_.pixelsPerMeter;
    if (rb->velocity != b.lastVel) {
        b2Body_SetLinearVelocity(b.body, {rb->velocity.x * inv, rb->velocity.y * inv});
        if (rb->velocity.x != 0.0f || rb->velocity.y != 0.0f) b2Body_SetAwake(b.body, true);
        b.lastVel = rb->velocity;
    }
    if (rb->angularVelocity != b.lastAngVel) {
        b2Body_SetAngularVelocity(b.body, radians(rb->angularVelocity));
        if (rb->angularVelocity != 0.0f) b2Body_SetAwake(b.body, true);
        b.lastAngVel = rb->angularVelocity;
    }
}

namespace {

// Is the tile at (c, r) one of the solid indexes? Reads the flat array in place, as tilemap_tile_at does (a list shorter than
// the map is empty past its end).
struct TileSolid {
    const std::int32_t* data;
    std::size_t have;
    int width;
    const std::vector<int>* solid;
    bool operator()(int c, int r) const {
        const std::size_t at = std::size_t(r) * std::size_t(width) + std::size_t(c);
        return at < have && is_solid_index(*solid, tile_index(data[at]));
    }
};

// One horizontal run of solid cells (columns c0..c1 of a row).
struct RowRun {
    int row, c0, c1;
};

// The material and events of every tile collider, the merged boxes and the pieces of a shaped tile alike.
b2ShapeDef tile_shape_def() {
    b2ShapeDef sd = b2DefaultShapeDef();
    sd.material.friction = 0.5f;
    sd.material.restitution = 0.0f;
    sd.filter.categoryBits = category_bits(0);
    sd.filter.maskBits = ~0ull;
    sd.enableSensorEvents = false;
    sd.enableContactEvents = true;
    sd.enableHitEvents = true;
    // pre_solve drops the contacts along a chunk border (update_tile_seams). Box2D reads this flag when a contact is
    // CREATED, and a neighbouring chunk can stream in while a body already touches this box, so the flag is on for every
    // tile box (one cheap callback per tile contact per step) instead of only once a second map exists.
    sd.enablePreSolveEvents = true;
    return sd;
}

}  // namespace

std::uint32_t Physics2D::add_tile_box(TileBody& tb, const Tilemap& tm, const WorldPose& pose, int c0, int c1, int r0,
                                      int r1) {
    const float inv = 1.0f / settings_.pixelsPerMeter;
    const bool iso = tilemap_isometric(tm);
    const float tw = tm.tileSize.x * pose.scale.x,
                th = (iso ? tilemap_ground_height(tm) : tm.tileSize.y) * pose.scale.y;
    const b2ShapeDef sd = tile_shape_def();
    TileBody::Box box;
    box.c0 = c0;
    box.c1 = c1;
    box.r0 = r0;
    box.r1 = r1;
    // Tilemap origin = TOP-LEFT corner, +Y up: tile (c, r) spans x in [c*tw, (c+1)*tw], y in [-(r+1)*th, -r*th].
    if (iso) {
        // The diamond of tile (c, r): centre ((c - r) * tw / 2, -(c + r + 1) * th / 2) (tw, th = the footprint, scaled).
        const float cx = float(c0 - r0) * tw * 0.5f, cy = -float(c0 + r0 + 1) * th * 0.5f;
        const float hx = std::max(tw * 0.5f * inv, kMinHalf), hy = std::max(th * 0.5f * inv, kMinHalf);
        const b2Vec2 pts[4] = {
            {cx * inv, cy * inv + hy}, {cx * inv - hx, cy * inv}, {cx * inv, cy * inv - hy}, {cx * inv + hx, cy * inv}};
        const b2Hull hull = b2ComputeHull(pts, 4);
        const b2Polygon poly = b2MakePolygon(&hull, 0.0f);
        box.shape = b2CreatePolygonShape(tb.body, &sd, &poly);
        box.rect = Rect::from_center({cx, cy}, {hx * 2 / inv, hy * 2 / inv});
    } else {
        const float cx = (float(c0 + c1 + 1) * 0.5f) * tw;
        const float cy = -(float(r0 + r1 + 1) * 0.5f) * th;
        const float hx = std::max(float(c1 - c0 + 1) * tw * 0.5f * inv, kMinHalf);
        const float hy = std::max(float(r1 - r0 + 1) * th * 0.5f * inv, kMinHalf);
        const b2Polygon poly = b2MakeOffsetBox(hx, hy, {cx * inv, cy * inv}, b2MakeRot(0.0f));
        box.shape = b2CreatePolygonShape(tb.body, &sd, &poly);
        box.rect = Rect::from_center({cx, cy}, {hx * 2 / inv, hy * 2 / inv});  // rotation ignored (debug)
    }
    register_shape(box.shape, tb.e, false, false);
    box.key = shape_key(box.shape);
    box.alive = true;
    std::uint32_t id;
    if (!tb.freeBoxes.empty()) {
        id = tb.freeBoxes.back();
        tb.freeBoxes.pop_back();
        tb.boxes[id] = box;
    } else {
        id = std::uint32_t(tb.boxes.size());
        tb.boxes.push_back(box);
    }
    for (int r = r0; r <= r1; ++r)
        std::fill(tb.boxAt.begin() + std::ptrdiff_t(std::size_t(r) * std::size_t(tb.cols) + std::size_t(c0)),
                  tb.boxAt.begin() + std::ptrdiff_t(std::size_t(r) * std::size_t(tb.cols) + std::size_t(c1) + 1),
                  id + 1);
    ++tb.boxesBuilt;
    return id;
}

void Physics2D::remove_tile_box(TileBody& tb, std::uint32_t id) {
    TileBody::Box& box = tb.boxes[id];
    deadNow_.push_back(box.key);
    b2DestroyShape(box.shape, false);
    for (int r = box.r0; r <= box.r1; ++r)
        std::fill(tb.boxAt.begin() + std::ptrdiff_t(std::size_t(r) * std::size_t(tb.cols) + std::size_t(box.c0)),
                  tb.boxAt.begin() + std::ptrdiff_t(std::size_t(r) * std::size_t(tb.cols) + std::size_t(box.c1) + 1),
                  0u);
    box.alive = false;
    tb.freeBoxes.push_back(id);
}

void Physics2D::add_shaped_cell(TileBody& tb, const Tilemap& tm, const WorldPose& pose, int cell, int raw,
                                const ShapedTile& st) {
    const float inv = 1.0f / settings_.pixelsPerMeter;
    const float tw = tm.tileSize.x * pose.scale.x, th = tm.tileSize.y * pose.scale.y;
    const int col = cell % tb.cols, row = cell / tb.cols;
    const int flags = tile_flags(raw);
    const b2ShapeDef sd = tile_shape_def();
    TileBody::ShapedCell& sc = tb.shapedCells[cell];
    sc.raw = raw;
    for (const std::vector<Vec2>& piece : st.pieces) {
        if (tb.shapedCount >= kMaxTileColliderShapes) {
            if (!tb.capNoted)
                fa::log(LogLevel::Warn, "physics",
                        "Tilemap " + tb.id + ": tile collision shapes reached the limit of " +
                            std::to_string(kMaxTileColliderShapes) +
                            " shapes; the cells after that have no collider (use fewer shaped cells, or merge them "
                            "into solidTiles)");
            tb.capNoted = true;
            break;
        }
        // The shape is in tile pixels, y down. A tile image is transposed first, then mirrored in x, then in y (tilemap.h),
        // so a point of the image lands where the renderer draws it. Cell (col, row) has its top-left corner at
        // (col * tw, -row * th) of the map, +y up.
        b2Vec2 pts[kMaxPiecePoints];
        const int n = int(std::min<std::size_t>(piece.size(), std::size_t(kMaxPiecePoints)));
        float minX = 0, minY = 0, maxX = 0, maxY = 0;
        for (int i = 0; i < n; ++i) {
            float fx = piece[std::size_t(i)].x / tm.tileSize.x, fy = piece[std::size_t(i)].y / tm.tileSize.y;
            if (flags & kTileTranspose) std::swap(fx, fy);
            if (flags & kTileFlipX) fx = 1.0f - fx;
            if (flags & kTileFlipY) fy = 1.0f - fy;
            const float lx = (float(col) + fx) * tw, ly = -(float(row) + fy) * th;
            pts[i] = {lx * inv, ly * inv};
            minX = i == 0 ? lx : std::min(minX, lx);
            maxX = i == 0 ? lx : std::max(maxX, lx);
            minY = i == 0 ? ly : std::min(minY, ly);
            maxY = i == 0 ? ly : std::max(maxY, ly);
        }
        // b2ComputeHull refuses a sliver or a set of points in a line (count 0): such a piece is dropped, never handed on.
        const b2Hull hull = b2ComputeHull(pts, n);
        if (hull.count < 3) {
            if (!tb.sliverNoted)
                fa::log(LogLevel::Warn, "physics",
                        "Tilemap " + tb.id + ": a collision shape of tile " + std::to_string(tile_index(raw)) +
                            " at cell (" + std::to_string(col) + ", " + std::to_string(row) +
                            ") is too thin or flat for the physics engine after scaling, so that piece has no collider "
                            "(this is said once per map)");
            tb.sliverNoted = true;
            continue;
        }
        const b2Polygon poly = b2MakePolygon(&hull, 0.0f);
        TileBody::ShapedPiece sp;
        sp.shape = b2CreatePolygonShape(tb.body, &sd, &poly);
        register_shape(sp.shape, tb.e, false, false);
        sp.key = shape_key(sp.shape);
        sp.rect = Rect::from_center({(minX + maxX) * 0.5f, (minY + maxY) * 0.5f}, {maxX - minX, maxY - minY});
        sc.pieces.push_back(sp);
        ++tb.shapedCount;
    }
}

void Physics2D::remove_shaped_cell(TileBody& tb, std::map<int, TileBody::ShapedCell>::iterator it) {
    for (const TileBody::ShapedPiece& sp : it->second.pieces) {
        deadNow_.push_back(sp.key);
        b2DestroyShape(sp.shape, false);
    }
    tb.shapedCount -= it->second.pieces.size();
    tb.shapedCells.erase(it);
}

// A cell whose tile has tileShapes keeps the pieces of its shapes for the tile value it holds (flags included: a flip moves
// them). The pieces of a cell are made and removed with that cell only, so an edit of a shaped cell touches no other collider.
bool Physics2D::update_shaped_cells(TileBody& tb, const Tilemap& tm, const TilemapSize& size, const WorldPose& pose,
                                    const std::vector<int>& cells, bool all) {
    (void)size;
    if (tb.shaped.empty()) return false;
    const std::size_t total = std::size_t(tb.cols) * std::size_t(tb.rows);
    const std::int32_t* data = std::as_const(tm.tiles).cdata();
    const std::size_t have = tm.tiles.size();
    bool changed = false;
    auto visit = [&](int cell) {
        if (cell < 0 || std::size_t(cell) >= total) return;
        const int raw = std::size_t(cell) < have ? data[std::size_t(cell)] : -1;
        const ShapedTile* st = raw >= 0 ? find_shaped_tile(tb.shaped, tile_index(raw)) : nullptr;
        auto old = tb.shapedCells.find(cell);
        if (!st && old == tb.shapedCells.end()) return;
        if (st && old != tb.shapedCells.end() && old->second.raw == raw) return;
        if (old != tb.shapedCells.end()) remove_shaped_cell(tb, old);
        if (st) add_shaped_cell(tb, tm, pose, cell, raw, *st);
        changed = true;
    };
    if (all) {
        for (std::size_t i = 0; i < total; ++i) visit(int(i));
    } else {
        for (int cell : cells) visit(cell);
    }
    return changed;
}

// The colliders of a map are ONE decomposition of its solid cells, whatever the edits that led there: every row is cut into
// its maximal horizontal runs, and a box is a maximal vertical stack of identical runs (same columns, consecutive rows). A
// fresh build and any sequence of edits give the same boxes, so a flat floor is one box however long it is (no seam for a
// body sliding along it to catch on), and a tall wall is one box. An edit changes the runs of its row only, and so the boxes
// that hold those runs, or that touch a new run above or below it: those are taken apart and stacked again (a box that comes
// out the same is not touched: its contacts and its shape stay). The work follows the run and the boxes the edit touches,
// not the size of the map.
bool Physics2D::update_tile_boxes(TileBody& tb, const Tilemap& tm, const TilemapSize& size, const WorldPose& pose,
                                  std::vector<int>& cells, bool all) {
    const int cols = tb.cols, rows = tb.rows;
    const std::size_t total = std::size_t(cols) * std::size_t(rows);
    const TileSolid solid{std::as_const(tm.tiles).cdata(), tm.tiles.size(), size.width, &tb.solid};
    if (!all) {
        std::sort(cells.begin(), cells.end());
        cells.erase(std::unique(cells.begin(), cells.end()), cells.end());
    }
    // The shaped tiles come first: they are not in `solid`, so the boxes below never see them.
    const bool shapedChanged = update_shaped_cells(tb, tm, size, pose, cells, all);
    // 1. The cells whose solidity is not what the boxes show (a write and its revert, a flag on a solid tile: none).
    std::vector<int> dirty;
    auto visit = [&](int cell) {
        if (cell < 0 || std::size_t(cell) >= total) return;
        if (solid(cell % cols, cell / cols) != (tb.boxAt[std::size_t(cell)] != 0)) dirty.push_back(cell);
    };
    if (all) {
        for (std::size_t i = 0; i < total; ++i) visit(int(i));
    } else {
        for (int cell : cells) visit(cell);
    }
    if (dirty.empty()) return shapedChanged;

    if (tilemap_isometric(tm)) {  // a diamond is its own shape: one per solid cell, nothing to merge
        for (int cell : dirty) {
            const std::uint32_t at = tb.boxAt[std::size_t(cell)];
            if (at != 0)
                remove_tile_box(tb, at - 1);
            else
                add_tile_box(tb, tm, pose, cell % cols, cell % cols, cell / cols, cell / cols);
        }
        return true;
    }

    // 2. Per row with a dirty cell: the columns a..b that cover every old run and every new run that touches one (extended
    // through the solid cells next to the dirty ones, which are the same in the old and the new state).
    struct Region {
        int row, a, b;
    };
    std::vector<Region> regions;
    for (int cell : dirty) {  // ascending: a row's cells come together, left to right
        const int r = cell / cols, c = cell % cols;
        if (!regions.empty() && regions.back().row == r)
            regions.back().b = c;
        else
            regions.push_back({r, c, c});
    }
    std::vector<std::uint32_t> affected;  // old boxes to take apart
    std::vector<RowRun> runs;             // the runs of the cells to stack again
    for (Region& g : regions) {
        while (g.a > 0 && solid(g.a - 1, g.row)) --g.a;
        while (g.b < cols - 1 && solid(g.b + 1, g.row)) ++g.b;
        const std::size_t rowBase = std::size_t(g.row) * std::size_t(cols);
        for (int c = g.a; c <= g.b; ++c)
            if (const std::uint32_t at = tb.boxAt[rowBase + std::size_t(c)]) affected.push_back(at - 1);
        // The new runs of the row inside the region; a box right above or below that is the same run joins them.
        for (int c = g.a; c <= g.b;) {
            if (!solid(c, g.row)) {
                ++c;
                continue;
            }
            const int start = c;
            while (c <= g.b && solid(c, g.row)) ++c;
            runs.push_back({g.row, start, c - 1});
            for (int nr : {g.row - 1, g.row + 1}) {
                if (nr < 0 || nr >= rows) continue;
                const std::uint32_t at = tb.boxAt[std::size_t(nr) * std::size_t(cols) + std::size_t(start)];
                if (at != 0 && tb.boxes[at - 1].c0 == start && tb.boxes[at - 1].c1 == c - 1) affected.push_back(at - 1);
            }
        }
    }
    std::sort(affected.begin(), affected.end());
    affected.erase(std::unique(affected.begin(), affected.end()), affected.end());
    // The rest of the runs of the old boxes: every row of a box, except where the row's region replaces its run.
    auto region_of = [&](int row) -> const Region* {
        auto it =
            std::lower_bound(regions.begin(), regions.end(), row, [](const Region& g, int r) { return g.row < r; });
        return it != regions.end() && it->row == row ? &*it : nullptr;
    };
    for (std::uint32_t id : affected) {
        const TileBody::Box& box = tb.boxes[id];
        for (int r = box.r0; r <= box.r1; ++r) {
            const Region* g = region_of(r);
            if (g && box.c0 <= g->b && box.c1 >= g->a) continue;  // inside the region: its new runs stand for it
            runs.push_back({r, box.c0, box.c1});
        }
    }

    // 3. Stack identical runs of consecutive rows into boxes (the same rule as a build from nothing).
    std::sort(runs.begin(), runs.end(),
              [](const RowRun& x, const RowRun& y) { return x.row != y.row ? x.row < y.row : x.c0 < y.c0; });
    struct NewBox {
        int c0, c1, r0, r1;
    };
    std::vector<NewBox> boxes;
    std::vector<std::size_t> prevIdx, curIdx;
    int prevRow = -2;
    for (std::size_t i = 0; i < runs.size();) {
        const int row = runs[i].row;
        if (row != prevRow + 1) prevIdx.clear();
        curIdx.clear();
        // Both rows are sorted by first column and their runs do not overlap: one sweep of the previous row's boxes
        // finds the one that starts at this run's column (O(runs) a row, not O(runs^2)).
        std::size_t j = 0;
        for (; i < runs.size() && runs[i].row == row; ++i) {
            while (j < prevIdx.size() && boxes[prevIdx[j]].c0 < runs[i].c0) ++j;
            bool joined = false;
            if (j < prevIdx.size() && boxes[prevIdx[j]].c0 == runs[i].c0 && boxes[prevIdx[j]].c1 == runs[i].c1) {
                boxes[prevIdx[j]].r1 = row;
                curIdx.push_back(prevIdx[j]);
                joined = true;
            }
            if (!joined) {
                boxes.push_back({runs[i].c0, runs[i].c1, row, row});
                curIdx.push_back(boxes.size() - 1);
            }
        }
        prevIdx.swap(curIdx);
        prevRow = row;
    }

    // 4. The old boxes that come out the same stay; the others go, and the new ones are made in the order of a fresh build
    // (by their first row, then their first column).
    std::sort(boxes.begin(), boxes.end(),
              [](const NewBox& x, const NewBox& y) { return x.r0 != y.r0 ? x.r0 < y.r0 : x.c0 < y.c0; });
    std::vector<bool> kept(boxes.size(), false);
    for (std::uint32_t id : affected) {
        const TileBody::Box& old = tb.boxes[id];
        auto it = std::lower_bound(boxes.begin(), boxes.end(), old, [](const NewBox& x, const TileBody::Box& y) {
            return x.r0 != y.r0 ? x.r0 < y.r0 : x.c0 < y.c0;
        });
        if (it != boxes.end() && it->r0 == old.r0 && it->c0 == old.c0 && it->c1 == old.c1 && it->r1 == old.r1)
            kept[std::size_t(it - boxes.begin())] = true;
        else
            remove_tile_box(tb, id);
    }
    for (std::size_t i = 0; i < boxes.size(); ++i)
        if (!kept[i]) add_tile_box(tb, tm, pose, boxes[i].c0, boxes[i].c1, boxes[i].r0, boxes[i].r1);
    return true;
}

void Physics2D::sync_tilemaps(World& world) {
    const float inv = 1.0f / settings_.pixelsPerMeter;
    for (Entity e : world.entities_with(&World::type_of<Tilemap>())) {
        if (!live(world, e)) continue;
        Tilemap* tm = world.get<Tilemap>(e);
        if (!tm) continue;
        const std::uint64_t key = e.bits();
        WorldPose pose = world_pose(world, e);
        // The size and the tiles are read in place; nothing is copied out of the Json while the map is unchanged.
        const TilemapSize size = tilemap_size(*tm);
        const std::uint64_t layoutHash = hash_tilemap_layout(*tm, size, pose);
        auto it = tiles_.find(key);
        if (it != tiles_.end() && (it->second.hash != layoutHash || it->second.id != world.id_of(e))) {
            destroy_tile_body(key);
            it = tiles_.end();
        }
        const bool active = world.active_in_hierarchy(e);

        if (it != tiles_.end()) {
            // The map is read again only when it is not what the colliders were built from (the stamp: same array, same
            // version, same size). The cells to look at are those of the recorded edits; when the edits do not explain the
            // change (a whole-array write, a write that bypassed set_tilemap_tile, an assignment from another Tilemap)
            // every cell is compared with what the boxes show. Either way only the cells whose solidity differs change a
            // box, so a write and its revert, or a flag on a solid tile, change nothing; and the stamp is refreshed in
            // every case.
            TileBody& tb = it->second;
            const TilemapStamp stamp = tilemap_stamp(*tm);
            if (!(tb.stamp == stamp)) {
                std::vector<int> cells;
                std::span<const TileEdit> edits;
                const bool explained = tilemap_edits_since(*tm, tb.stamp, edits);
                if (explained) {
                    cells.reserve(edits.size());
                    // An edit's indices have no flags: a shaped tile is looked at whenever it is written (a flip moves its
                    // pieces), a whole-cell tile only when its solidity changes.
                    for (const TileEdit& ed : edits)
                        if (is_solid_index(tb.solid, ed.oldIndex) != is_solid_index(tb.solid, ed.newIndex) ||
                            (!tb.shaped.empty() &&
                             (find_shaped_tile(tb.shaped, ed.oldIndex) || find_shaped_tile(tb.shaped, ed.newIndex))))
                            cells.push_back(ed.cell);
                } else {
                    ++tb.fullScans;
                }
                // Bodies resting on a removed tile must not stay asleep on thin air.
                if (update_tile_boxes(tb, *tm, size, pose, cells, !explained)) wake_after_teleport(tb.body);
                tb.stamp = stamp;
            }
        } else {
            // A map found to have no collision stays that way while its layout hash (size, tileSize, scale, solidTiles and
            // tileShapes) is the same: nothing is read or parsed again.
            auto noBody = tileNoBody_.find(key);
            if (noBody != tileNoBody_.end() && noBody->second.hash == layoutHash) {
                noBody->second.seen = stepCounter_;
                if (auto noted = tileShapeNoted_.find(key); noted != tileShapeNoted_.end())
                    noted->second.seen =
                        stepCounter_;  // the log memory of this map lives as long as the map is visited
                continue;
            }
            std::vector<int> solid = read_solid(*tm);
            std::vector<ShapedTile> shaped;
            const std::uint64_t shapesHash = hash_tile_shapes(*tm);
            if (shapesHash != 0 && !size.empty()) {
                // Parsed every time a body is built: the shapes are the collision of a map that has no solidTiles, so a
                // rebuild (a scale or tileSize change, the tiles emptied and restored) must find them again. `known` only
                // keeps the log quiet: the problems of these shapes were said already.
                auto noted = tileShapeNoted_.find(key);
                const bool known = noted != tileShapeNoted_.end() && noted->second.hash == shapesHash;
                std::vector<std::string> notes;
                if (tilemap_isometric(*tm)) {
                    notes.push_back(
                        "tileShapes are ignored on an isometric map (its cells collide as whole diamonds: list "
                        "the tile in solidTiles)");
                } else if (!(tm->tileSize.x > 0.0f) || !(tm->tileSize.y > 0.0f)) {
                    notes.push_back("tileShapes need a tileSize above 0, so no tile has a collision shape");
                } else {
                    shaped = make_shaped_tiles(tm->tileShapes, tm->tileSize, notes);
                }
                if (!known) {
                    for (const std::string& n : notes)
                        fa::log(LogLevel::Warn, "physics", "Tilemap " + world.id_of(e) + ": " + n);
                    tileShapeNoted_[key].hash = shapesHash;
                }
                tileShapeNoted_[key].seen = stepCounter_;
                // A tile with shapes collides with them instead of its whole cell: it leaves the whole-cell list.
                solid.erase(std::remove_if(solid.begin(), solid.end(),
                                           [&](int t) { return find_shaped_tile(shaped, t) != nullptr; }),
                            solid.end());
            }
            if ((solid.empty() && shaped.empty()) || size.empty()) {
                tileNoBody_[key] = {layoutHash, stepCounter_};  // no collision: read no tile, and do not parse again
                continue;
            }
            tileNoBody_.erase(key);
            TileBody tb;
            tb.e = e;
            tb.id = world.id_of(e);
            tb.hash = layoutHash;
            tb.stamp = tilemap_stamp(*tm);
            tb.cols = size.width;
            tb.rows = size.height;
            tb.boxAt.assign(std::size_t(size.width) * std::size_t(size.height), 0u);
            tb.solid = std::move(solid);
            tb.shaped = std::move(shaped);
            tb.pos = pose.position;
            tb.rotZ = pose.rotZ;
            tb.ortho = !tilemap_isometric(*tm);
            tb.tw = tm->tileSize.x * pose.scale.x;
            tb.th = tm->tileSize.y * pose.scale.y;
            b2BodyDef bd = b2DefaultBodyDef();
            bd.type = b2_staticBody;
            bd.position = {pose.position.x * inv, pose.position.y * inv};
            bd.rotation = b2MakeRot(radians(pose.rotZ));
            tb.body = b2CreateBody(world_, &bd);
            std::vector<int> none;
            update_tile_boxes(tb, *tm, size, pose, none, true);
            it = tiles_.emplace(key, std::move(tb)).first;
        }
        TileBody& tb = it->second;
        tb.seen = stepCounter_;
        // Tilemap moved by gameplay: teleport the static body.
        if (active && (std::fabs(pose.position.x - tb.pos.x) > 1e-3f || std::fabs(pose.position.y - tb.pos.y) > 1e-3f ||
                       std::fabs(wrap_deg(pose.rotZ - tb.rotZ)) > 1e-3f)) {
            b2Body_SetTransform(tb.body, {pose.position.x * inv, pose.position.y * inv}, b2MakeRot(radians(pose.rotZ)));
            wake_after_teleport(tb.body);  // bodies asleep on the map must not be left behind
            tb.pos = pose.position;
            tb.rotZ = pose.rotZ;
        }
        if (active != b2Body_IsEnabled(tb.body)) {
            if (active)
                b2Body_Enable(tb.body);
            else
                b2Body_Disable(tb.body);
        }
        tb.active = active;
    }
}

// The seams between the chunks of a tilemap cut into pieces (tilemap.split_cells, a streamed 2D world): every chunk is its own
// Tilemap and so its own boxes, and the corners where two boxes of a flat floor meet are ghost vertices: a box sliding along the
// floor catches on the vertical face at the border, a circle or capsule is slowed by the speculative contact of the corner. A box
// side whose every neighbouring cell is a solid cell of ANOTHER (loaded, active, axis-aligned, same tile size, on the same tile
// grid) tilemap is not a surface: it is marked in ShapeInfo::seams, and pre_solve drops the contacts whose normal points out of
// that side. The neighbour's own box makes the real contact there. A side that is only partly covered is a real face and is not
// marked. Only recomputed when a tilemap was made, rebuilt, edited, moved or removed since the last time; with fewer than two
// such tilemaps nothing is marked.
void Physics2D::update_tile_seams() {
    std::uint64_t sig = 0x9E3779B97F4A7C15ull;
    auto mix = [&sig](std::uint64_t v) { sig ^= v + 0x9E3779B97F4A7C15ull + (sig << 6) + (sig >> 2); };
    std::vector<TileBody*> maps;
    for (auto& [key, tb] : tiles_) {
        if (!tb.ortho || !tb.active || !(tb.tw > 0.0f) || !(tb.th > 0.0f) || std::fabs(wrap_deg(tb.rotZ)) > 1e-3f ||
            B2_IS_NULL(tb.body))
            continue;
        maps.push_back(&tb);
    }
    std::sort(maps.begin(), maps.end(), [](const TileBody* a, const TileBody* b) { return a->e.bits() < b->e.bits(); });
    for (const TileBody* tb : maps) {
        mix(tb->e.bits());
        mix(tb->hash);
        mix(tb->stamp.arrayId);
        mix(tb->stamp.version);
        std::uint32_t px, py;
        std::memcpy(&px, &tb->pos.x, 4);
        std::memcpy(&py, &tb->pos.y, 4);
        mix((std::uint64_t(px) << 32) | py);
    }
    mix(maps.size());
    if (sig == seamSig_) return;
    seamSig_ = sig;

    auto set_seams = [this](TileBody::Box& box, std::uint8_t seams) {
        if (box.seams == seams) return;
        box.seams = seams;
        auto it = shapes_.find(box.key);
        if (it != shapes_.end()) it->second.seams = seams;
    };
    bool any = false;
    const bool pairs = maps.size() >= 2;
    for (auto& [key, tb] : tiles_) {
        (void)key;
        const bool eligible = pairs && std::find(maps.begin(), maps.end(), &tb) != maps.end();
        for (TileBody::Box& box : tb.boxes) {
            if (!box.alive) continue;
            std::uint8_t seams = 0;
            if (eligible) {
                // is the cell (x, y) (world units) a solid cell of a tilemap other than tb?
                auto solid_at = [&](double x, double y) {
                    for (const TileBody* n : maps) {
                        if (n == &tb || std::fabs(n->tw - tb.tw) > 1e-4f || std::fabs(n->th - tb.th) > 1e-4f) continue;
                        const double gx = double(n->pos.x - tb.pos.x) / double(tb.tw),
                                     gy = double(n->pos.y - tb.pos.y) / double(tb.th);
                        if (std::fabs(gx - std::round(gx)) > 1e-3 || std::fabs(gy - std::round(gy)) > 1e-3) continue;
                        const double fc = (x - double(n->pos.x)) / double(n->tw),
                                     fr = (double(n->pos.y) - y) / double(n->th);
                        if (!std::isfinite(fc) || !std::isfinite(fr) || fc < 0.0 || fr < 0.0 || fc >= double(n->cols) ||
                            fr >= double(n->rows))
                            continue;
                        const int c = int(fc), r = int(fr);
                        if (n->boxAt[std::size_t(r) * std::size_t(n->cols) + std::size_t(c)] != 0u) return true;
                    }
                    return false;
                };
                const double x0 = double(tb.pos.x) + double(box.c0) * double(tb.tw),
                             x1 = double(tb.pos.x) + double(box.c1 + 1) * double(tb.tw);
                const double yTop = double(tb.pos.y) - double(box.r0) * double(tb.th),
                             yBot = double(tb.pos.y) - double(box.r1 + 1) * double(tb.th);
                auto side_covered = [&](bool vertical, double fixedCoord, double from, double step, int count) {
                    for (int i = 0; i < count; ++i) {
                        const double mid = from + (double(i) + 0.5) * step;
                        if (!(vertical ? solid_at(fixedCoord, mid) : solid_at(mid, fixedCoord))) return false;
                    }
                    return true;
                };
                const int nc = box.c1 - box.c0 + 1, nr = box.r1 - box.r0 + 1;
                const double hw = 0.5 * double(tb.tw), hh = 0.5 * double(tb.th);
                if (box.c0 == 0 && side_covered(true, x0 - hw, yBot, double(tb.th), nr)) seams |= 1u;
                if (box.c1 == tb.cols - 1 && side_covered(true, x1 + hw, yBot, double(tb.th), nr)) seams |= 2u;
                if (box.r0 == 0 && side_covered(false, yTop + hh, x0, double(tb.tw), nc)) seams |= 4u;
                if (box.r1 == tb.rows - 1 && side_covered(false, yBot - hh, x0, double(tb.tw), nc)) seams |= 8u;
            }
            set_seams(box, seams);
            if (seams != 0) any = true;
        }
    }
    seamsInUse_ = any;
}

void Physics2D::writeback(World& world, Entity e, Body& b, RigidBody2D* rb) {
    if (b.type == BodyType::Static || !b.enabled || world.bone_frame(e) || network_placed(world, e)) return;
    const float ppm = settings_.pixelsPerMeter;
    if (b2Body_IsAwake(b.body)) {
        b2Vec2 p = b2Body_GetPosition(b.body);
        float ang = b2Rot_GetAngle(b2Body_GetRotation(b.body));
        float unwrapped = b.lastB2Angle + wrap_pi(ang - b.lastB2Angle);
        if (p.x != b.lastB2Pos.x || p.y != b.lastB2Pos.y || unwrapped != b.lastB2Angle) {
            WorldPose cur = world_pose(world, e);
            Transform* t = world.get<Transform>(e);
            float newRot = degrees(unwrapped);
            if (t) t->rotation.z += newRot - cur.rotZ;
            world.set_world_position(e, {p.x * ppm, p.y * ppm, cur.position.z});
            WorldPose after = world_pose(world, e);
            b.lastPos = after.position;
            b.lastRotZ = after.rotZ;
            b.lastB2Pos = p;
            b.lastB2Angle = unwrapped;
            b.contAngle = unwrapped;
        }
    }
    if (rb) {
        b2Vec2 v = b2Body_GetLinearVelocity(b.body);
        rb->velocity = {(v.x - b.carryVel.x) * ppm,
                        (v.y - b.carryVel.y) * ppm};  // relative to the platform carrying it
        rb->angularVelocity = degrees(b2Body_GetAngularVelocity(b.body));
        b.lastVel = rb->velocity;
        b.lastAngVel = rb->angularVelocity;
    }
}

void Physics2D::collect_events(World& world) {
    const float ppm = settings_.pixelsPerMeter;
    b2ContactEvents ce = b2World_GetContactEvents(world_);
    std::map<std::pair<std::uint64_t, std::uint64_t>, float> hits;
    for (int i = 0; i < ce.hitCount; ++i) {
        const b2ContactHitEvent& h = ce.hitEvents[i];
        auto k = std::make_pair(shape_key(h.shapeIdA), shape_key(h.shapeIdB));
        hits[k] = std::max(hits[k], h.approachSpeed * ppm);
    }
    auto& out = world.events().collisions;
    for (int i = 0; i < ce.beginCount; ++i) {
        const b2ContactBeginTouchEvent& ev = ce.beginEvents[i];
        Entity a = entity_of_alive(world, ev.shapeIdA, nullptr);
        Entity b = entity_of_alive(world, ev.shapeIdB, nullptr);
        if (a.is_null() || b.is_null() || a == b) continue;
        CollisionEvent c;
        c.phase = CollisionEvent::Phase::Begin;
        c.a = a;
        c.b = b;
        c.trigger = false;
        c.normal = {ev.manifold.normal.x, ev.manifold.normal.y, 0.0f};
        if (ev.manifold.pointCount > 0) {
            b2Vec2 pt = ev.manifold.points[0].point;
            if (ev.manifold.pointCount > 1) {
                pt = {(pt.x + ev.manifold.points[1].point.x) * 0.5f, (pt.y + ev.manifold.points[1].point.y) * 0.5f};
            }
            c.point = {pt.x * ppm, pt.y * ppm, 0.0f};
        } else {
            c.point = world.world_position(a);
        }
        auto it = hits.find({shape_key(ev.shapeIdA), shape_key(ev.shapeIdB)});
        if (it == hits.end()) it = hits.find({shape_key(ev.shapeIdB), shape_key(ev.shapeIdA)});
        c.impulse = it != hits.end() ? it->second : 0.0f;
        out.push_back(c);
    }
    for (int i = 0; i < ce.endCount; ++i) {
        const b2ContactEndTouchEvent& ev = ce.endEvents[i];
        Entity a = entity_of_alive(world, ev.shapeIdA, nullptr);
        Entity b = entity_of_alive(world, ev.shapeIdB, nullptr);
        if (a.is_null() || b.is_null() || a == b) continue;
        CollisionEvent c;
        c.phase = CollisionEvent::Phase::End;
        c.a = a;
        c.b = b;
        out.push_back(c);
    }
    b2SensorEvents se = b2World_GetSensorEvents(world_);
    auto sensor_event = [&](b2ShapeId s, b2ShapeId v, CollisionEvent::Phase ph) {
        Entity a = entity_of_alive(world, s, nullptr);
        Entity b = entity_of_alive(world, v, nullptr);
        if (a.is_null() || b.is_null() || a == b) return;
        CollisionEvent c;
        c.phase = ph;
        c.a = a;
        c.b = b;
        c.trigger = true;
        if (ph == CollisionEvent::Phase::Begin) {
            Vec3 pa = world.world_position(a), pb = world.world_position(b);
            Vec3 d = pb - pa;
            c.normal = normalize(Vec3{d.x, d.y, 0.0f});
            c.point = pb;
        }
        out.push_back(c);
    };
    for (int i = 0; i < se.beginCount; ++i)
        sensor_event(se.beginEvents[i].sensorShapeId, se.beginEvents[i].visitorShapeId, CollisionEvent::Phase::Begin);
    for (int i = 0; i < se.endCount; ++i) {
        // Shapes may already be destroyed; the lookup table still knows them for one more step.
        sensor_event(se.endEvents[i].sensorShapeId, se.endEvents[i].visitorShapeId, CollisionEvent::Phase::End);
    }
}

namespace {
// Tight (non-fattened) world AABB of a shape at its body's current transform.
b2AABB tight_aabb(b2ShapeId id) {
    const b2Transform xf = b2Body_GetTransform(b2Shape_GetBody(id));
    switch (b2Shape_GetType(id)) {
        case b2_circleShape: {
            b2Circle c = b2Shape_GetCircle(id);
            return b2ComputeCircleAABB(&c, xf);
        }
        case b2_capsuleShape: {
            b2Capsule c = b2Shape_GetCapsule(id);
            return b2ComputeCapsuleAABB(&c, xf);
        }
        case b2_polygonShape: {
            b2Polygon p = b2Shape_GetPolygon(id);
            return b2ComputePolygonAABB(&p, xf);
        }
        default: return b2Shape_GetAABB(id);
    }
}
}  // namespace

// One-way platforms (Box2D pre-solve; read-only, so it may run on a job thread). The contact is kept
// only if the visitor's bottom was above the platform's top (previous-step AABBs, small speed-based slop for soft
// contact penetration). Rising bodies are below the top until they clear it, so they pass through; at the apex
// inside the platform they are still below the top, so they never get popped up.
bool Physics2D::pre_solve(b2ShapeId idA, b2ShapeId idB, b2Manifold* m, void* ctx) {
    const auto* self = static_cast<const Physics2D*>(ctx);
    auto fa = self->shapes_.find(shape_key(idA));
    auto fb = self->shapes_.find(shape_key(idB));
    if (self->seamsInUse_) {
        // A contact that pushes out of a tile box side that lies against another tilemap's solid cells is a ghost of the seam.
        constexpr float k = 1e-3f;
        auto ghost = [](std::uint8_t s, b2Vec2 d) {
            return ((s & 1u) && d.x < -k) || ((s & 2u) && d.x > k) || ((s & 4u) && d.y > k) || ((s & 8u) && d.y < -k);
        };
        const b2Vec2 n = m->normal;  // from A to B
        if (fa != self->shapes_.end() && fa->second.seams && ghost(fa->second.seams, n)) return false;
        if (fb != self->shapes_.end() && fb->second.seams && ghost(fb->second.seams, {-n.x, -n.y})) return false;
    }
    const bool aOne = fa != self->shapes_.end() && fa->second.oneWay;
    const bool bOne = fb != self->shapes_.end() && fb->second.oneWay;
    if (!aOne && !bOne) return true;
    if (aOne && bOne) return true;
    const b2ShapeId plat = aOne ? idA : idB, vis = aOne ? idB : idA;
    const b2BodyId pb = b2Shape_GetBody(plat), vb = b2Shape_GetBody(vis);
    const b2Rot q = b2Body_GetRotation(pb);
    const float up = q.c >= 0.0f ? 1.0f : -1.0f;  // platform +Y has y = cos(rotation)
    const b2AABB pa = tight_aabb(plat), va = tight_aabb(vis);
    const float platTop = up > 0 ? pa.upperBound.y : -pa.lowerBound.y;
    const float visBottom = up > 0 ? va.lowerBound.y : -va.upperBound.y;
    const float relV = up * (b2Body_GetLinearVelocity(vb).y - b2Body_GetLinearVelocity(pb).y);
    const float slop = 0.06f + std::max(0.0f, -relV) * (1.0f / 30.0f);
    return visBottom >= platTop - slop;
}

// Creates/updates/destroys bodies so they match the components, without simulating. Called by step()
// and by the engine before scripts run, so bodies exist (and can be ray-cast) from the first frame.
void Physics2D::sync(World& world) {
    ensure_world(world);
    ++stepCounter_;
    const float inv = 1.0f / settings_.pixelsPerMeter;
    Vec2 g = world.settings().gravity2D;
    if (g.x != lastGravity_.x || g.y != lastGravity_.y) {
        b2World_SetGravity(world_, {g.x * inv, g.y * inv});
        for_each_in_order(bodies_, [](Body& body) {
            if (body.type == BodyType::Dynamic && body.enabled) b2Body_SetAwake(body.body, true);
        });
        lastGravity_ = g;
    }

    // ---- 1. sync bodies with components (creation order)
    order_.clear();
    for (Entity e : world.entities()) {
        RigidBody2D* rb = world.get<RigidBody2D>(e);
        Collider2D* col = world.get<Collider2D>(e);
        if (col && !col->enabled) col = nullptr;  // a disabled collider is as good as absent: no queries or contacts
        if ((!rb && !col) || world.pending_destroy(e)) continue;  // pending destroy: never seen -> swept below
        sync_entity(world, e, rb, col);
    }
    sync_tilemaps(world);
    // sweep: destroyed entities / removed components
    keys_.clear();
    for (const auto& [key, b] : bodies_)
        if (b.seen != stepCounter_ || !live(world, b.e)) keys_.push_back(key);
    std::sort(keys_.begin(), keys_.end());
    for (const std::uint64_t k : keys_) {
        destroy_body(bodies_.find(k)->second);
        bodies_.erase(k);
    }
    keys_.clear();
    for (const auto& [key, tb] : tiles_)
        if (tb.seen != stepCounter_ || !live(world, tb.e)) keys_.push_back(key);
    std::sort(keys_.begin(), keys_.end());
    for (const std::uint64_t k : keys_) {
        destroy_tile_body(k);
        tileShapeNoted_.erase(k);  // the map is gone: its log memory goes with it
    }
    // The notes of a Tilemap that never had a body: dropped once the map is not visited any more (destroyed).
    std::erase_if(tileNoBody_, [&](const auto& kv) { return kv.second.seen != stepCounter_; });
    std::erase_if(tileShapeNoted_, [&](const auto& kv) {
        return kv.second.seen != stepCounter_ && tiles_.find(kv.first) == tiles_.end();
    });
    update_tile_seams();
    sync_joints(world);  // after the bodies: a joint needs both of its bodies to exist
    apply_carry(world);
    soft_.sync(world, settings_.pixelsPerMeter);
}

// A dynamic body resting on a kinematic one (found by find_carriers after the last step) is carried by it, as in 3D:
// its velocity is its own (RigidBody2D.velocity, what a
// script sets) PLUS the platform's, so friction sees no relative motion and `velocity.x = 0` means "stand still on it".
void Physics2D::apply_carry(World& world) {
    const float inv = 1.0f / settings_.pixelsPerMeter;
    // Only a body that has a carrier, or still has a platform's velocity, can change; those go by key.
    keys_.clear();
    for (const auto& [key, b] : bodies_) {
        if (!b.enabled || !b.hasRigid || b.type != BodyType::Dynamic) continue;
        if (!b.carrier.is_null() || b.carryVel.x != 0.0f || b.carryVel.y != 0.0f) keys_.push_back(key);
    }
    std::sort(keys_.begin(), keys_.end());
    for (const std::uint64_t key : keys_) {
        Body& b = bodies_.find(key)->second;
        b2Vec2 cv{0, 0};
        auto ci = b.carrier.is_null() ? bodies_.end() : bodies_.find(b.carrier.bits());
        if (ci != bodies_.end() && ci->second.enabled && ci->second.type == BodyType::Kinematic) {
            cv = b2Body_GetLinearVelocity(ci->second.body);
        } else {
            b.carrier = Entity{};
        }
        if (cv.x == 0.0f && cv.y == 0.0f && b.carryVel.x == 0.0f && b.carryVel.y == 0.0f) continue;
        RigidBody2D* rb = world.get<RigidBody2D>(b.e);
        if (!rb) continue;
        b2Body_SetLinearVelocity(b.body, {rb->velocity.x * inv + cv.x, rb->velocity.y * inv + cv.y});
        if (cv.x != 0.0f || cv.y != 0.0f) b2Body_SetAwake(b.body, true);
        b.carryVel = cv;
    }
}

void Physics2D::find_carriers() {
    std::vector<b2ContactData> cd;
    for (auto& [key, b] : bodies_) {
        b.carrier = Entity{};
        if (!b.enabled || !b.hasRigid || b.type != BodyType::Dynamic || !b2Body_IsValid(b.body)) continue;
        const int cap = b2Body_GetContactCapacity(b.body);
        if (cap <= 0) continue;
        cd.resize(static_cast<std::size_t>(cap));
        const int n = b2Body_GetContactData(b.body, cd.data(), cap);
        for (int i = 0; i < n && b.carrier.is_null(); ++i) {
            const b2ContactData& c = cd[std::size_t(i)];
            if (c.manifold.pointCount <= 0) continue;
            const bool weAreA = B2_ID_EQUALS(b2Shape_GetBody(c.shapeIdA), b.body);
            const b2ShapeId other = weAreA ? c.shapeIdB : c.shapeIdA;
            if (b2Body_GetType(b2Shape_GetBody(other)) != b2_kinematicBody || b2Shape_IsSensor(other)) continue;
            const b2Vec2 up =
                weAreA ? b2Vec2{-c.manifold.normal.x, -c.manifold.normal.y} : c.manifold.normal;  // platform -> us
            float sep = c.manifold.points[0].separation;
            if (c.manifold.pointCount > 1) sep = std::min(sep, c.manifold.points[1].separation);
            if (up.y > 0.7f && sep <= 0.02f) b.carrier = entity_of(other);
        }
    }
}

// ---------------------------------------------------------------- joints ----
namespace {

float clamp_hinge_deg(float deg) { return std::clamp(deg, -178.0f, 178.0f); }

}  // namespace

void Physics2D::destroy_joint(std::uint64_t key) {
    auto it = joints_.find(key);
    if (it == joints_.end()) return;
    if (B2_IS_NON_NULL(it->second.joint) && b2Joint_IsValid(it->second.joint))
        b2DestroyJoint(it->second.joint);  // not after its body died
    joints_.erase(it);
}

void Physics2D::sync_joints(World& world) {
    const float inv = 1.0f / settings_.pixelsPerMeter;
    const float ppm = settings_.pixelsPerMeter;
    for (Entity e : world.entities_with(&World::type_of<Joint2D>())) {
        if (!live(world, e)) continue;
        Joint2D* j = world.get<Joint2D>(e);
        if (!j) continue;
        const std::uint64_t key = e.bits();
        const bool toWorld = j->connected.is_null();
        auto itA = bodies_.find(key);
        auto itB = toWorld ? bodies_.end() : bodies_.find(j->connected.bits());
        std::string problem;
        std::string fix =
            "Add a RigidBody2D to both entities, or leave `connected` empty to pin the joint to the world.";
        if (world.has<SoftBody2D>(e) ||
            (!toWorld && live(world, j->connected) && world.has<SoftBody2D>(j->connected))) {
            problem = "a Joint2D cannot join a soft body (SoftBody2D)";
            fix = "Join rigid bodies, or move what hangs from the soft body from a script.";
        } else if (itA == bodies_.end())
            problem = "this entity has no RigidBody2D or Collider2D, so it has no body to join";
        else if (!toWorld && j->connected == e)
            problem = "`connected` names the entity itself";
        else if (!toWorld && !live(world, j->connected))
            problem = "the `connected` entity no longer exists";
        else if (!toWorld && itB == bodies_.end())
            problem = "the connected entity '" + world.id_of(j->connected) + "' has no RigidBody2D or Collider2D";
        if (!problem.empty()) {
            destroy_joint(key);
            if (jointWarned_.insert(key).second)
                FA_WARN("physics", "Joint2D on '{}' is ignored: {}. {}", world.id_of(e), problem, fix);
            continue;
        }
        jointWarned_.erase(key);

        const WorldPose poseA = world_pose(world, e);
        const WorldPose poseB = toWorld ? WorldPose{} : world_pose(world, j->connected);
        const b2BodyId self = itA->second.body;
        if (toWorld && B2_IS_NULL(ground_)) {
            b2BodyDef gd = b2DefaultBodyDef();
            gd.type = b2_staticBody;
            ground_ = b2CreateBody(world_, &gd);
        }
        const b2BodyId bodyA = toWorld ? ground_ : itB->second.body;
        const b2BodyId bodyB = self;
        // Box2D's body A is the connected one (or the world) and body B is this entity: a positive angle, motor speed
        // and translation then move THIS entity counter-clockwise / along +axis relative to what it is joined to.

        // What makes a different joint: rebuilt when it changes (the bodies themselves included, a rebuilt body loses its joints).
        const std::uint64_t shapeHash = joint_shape_hash(*j, poseA, poseB, bodyA, bodyB);
        // What is applied to the live joint.
        Hasher th;
        th.add(j->enableLimit);
        th.add(j->lowerLimit);
        th.add(j->upperLimit);
        th.add(j->enableMotor);
        th.add(j->motorSpeed);
        th.add(j->maxMotorTorque);
        th.add(j->enableSpring);
        th.add(j->springHertz);
        th.add(j->dampingRatio);
        th.add(j->length);

        auto it = joints_.find(key);
        if (it != joints_.end() && (it->second.shape != shapeHash || !b2Joint_IsValid(it->second.joint))) {
            destroy_joint(key);
            it = joints_.end();
        }
        if (it == joints_.end()) {
            const b2Vec2 lb{j->anchor.x * poseA.scale.x * inv, j->anchor.y * poseA.scale.y * inv};
            const b2Vec2 la = toWorld ? b2Vec2{j->connectedAnchor.x * inv, j->connectedAnchor.y * inv}
                                      : b2Vec2{j->connectedAnchor.x * poseB.scale.x * inv,
                                               j->connectedAnchor.y * poseB.scale.y * inv};
            JointRec rec;
            rec.type = j->type;
            rec.referenceAngle = b2RelativeAngle(b2Body_GetRotation(bodyB), b2Body_GetRotation(bodyA));
            const b2Vec2 wa = b2Body_GetWorldPoint(bodyA, la), wb = b2Body_GetWorldPoint(bodyB, lb);
            rec.restLength = std::max(b2Distance(wa, wb), 0.01f);
            switch (j->type) {
                case JointType2D::Revolute: {
                    b2RevoluteJointDef d = b2DefaultRevoluteJointDef();
                    d.bodyIdA = bodyA;
                    d.bodyIdB = bodyB;
                    d.localAnchorA = la;
                    d.localAnchorB = lb;
                    d.referenceAngle = rec.referenceAngle;
                    d.collideConnected = j->collideConnected;
                    rec.joint = b2CreateRevoluteJoint(world_, &d);
                    break;
                }
                case JointType2D::Prismatic: {
                    b2PrismaticJointDef d = b2DefaultPrismaticJointDef();
                    d.bodyIdA = bodyA;
                    d.bodyIdB = bodyB;
                    d.localAnchorA = la;
                    d.localAnchorB = lb;
                    const Vec2 ax = length(j->axis) > 1e-6f ? normalize(j->axis) : Vec2{1, 0};
                    d.localAxisA = {ax.x, ax.y};
                    d.referenceAngle = rec.referenceAngle;
                    d.collideConnected = j->collideConnected;
                    rec.joint = b2CreatePrismaticJoint(world_, &d);
                    break;
                }
                case JointType2D::Distance: {
                    b2DistanceJointDef d = b2DefaultDistanceJointDef();
                    d.bodyIdA = bodyA;
                    d.bodyIdB = bodyB;
                    d.localAnchorA = la;
                    d.localAnchorB = lb;
                    d.length = j->length > 0.0f ? j->length * inv : rec.restLength;
                    d.collideConnected = j->collideConnected;
                    rec.joint = b2CreateDistanceJoint(world_, &d);
                    break;
                }
                case JointType2D::Weld: {
                    b2WeldJointDef d = b2DefaultWeldJointDef();
                    d.bodyIdA = bodyA;
                    d.bodyIdB = bodyB;
                    d.localAnchorA = la;
                    d.localAnchorB = lb;
                    d.referenceAngle = rec.referenceAngle;
                    d.collideConnected = j->collideConnected;
                    rec.joint = b2CreateWeldJoint(world_, &d);
                    break;
                }
            }
            rec.shape = shapeHash;
            rec.tuning = ~th.h;  // never equal: the first pass applies the tuning
            it = joints_.emplace(key, rec).first;
        }
        JointRec& rec = it->second;
        rec.seen = stepCounter_;
        if (rec.tuning != th.h) {
            rec.tuning = th.h;
            const b2JointId id = rec.joint;
            const float torque = j->maxMotorTorque / (ppm * ppm), force = j->maxMotorTorque / ppm;
            const float hertz = std::max(j->springHertz, 0.0f), damping = std::max(j->dampingRatio, 0.0f);
            switch (j->type) {
                case JointType2D::Revolute: {
                    float lo = radians(clamp_hinge_deg(j->lowerLimit)), hi = radians(clamp_hinge_deg(j->upperLimit));
                    if (lo > hi) std::swap(lo, hi);
                    b2RevoluteJoint_SetLimits(id, lo, hi);
                    b2RevoluteJoint_EnableLimit(id, j->enableLimit);
                    b2RevoluteJoint_SetSpringHertz(id, hertz);
                    b2RevoluteJoint_SetSpringDampingRatio(id, damping);
                    b2RevoluteJoint_EnableSpring(id, j->enableSpring);
                    b2RevoluteJoint_SetMotorSpeed(id, radians(j->motorSpeed));
                    b2RevoluteJoint_SetMaxMotorTorque(id, torque);
                    b2RevoluteJoint_EnableMotor(id, j->enableMotor);
                    break;
                }
                case JointType2D::Prismatic: {
                    float lo = j->lowerLimit * inv, hi = j->upperLimit * inv;
                    if (lo > hi) std::swap(lo, hi);
                    b2PrismaticJoint_SetLimits(id, lo, hi);
                    b2PrismaticJoint_EnableLimit(id, j->enableLimit);
                    b2PrismaticJoint_SetSpringHertz(id, hertz);
                    b2PrismaticJoint_SetSpringDampingRatio(id, damping);
                    b2PrismaticJoint_EnableSpring(id, j->enableSpring);
                    b2PrismaticJoint_SetMotorSpeed(id, j->motorSpeed * inv);
                    b2PrismaticJoint_SetMaxMotorForce(id, force);
                    b2PrismaticJoint_EnableMotor(id, j->enableMotor);
                    break;
                }
                case JointType2D::Distance: {
                    b2DistanceJoint_SetLength(id, j->length > 0.0f ? j->length * inv : rec.restLength);
                    float lo = j->lowerLimit * inv, hi = j->upperLimit * inv;
                    if (lo > hi) std::swap(lo, hi);
                    b2DistanceJoint_SetLengthRange(id, lo, std::max(hi, lo));
                    b2DistanceJoint_EnableLimit(id, j->enableLimit);
                    b2DistanceJoint_SetSpringHertz(id, hertz);
                    b2DistanceJoint_SetSpringDampingRatio(id, damping);
                    b2DistanceJoint_EnableSpring(id, j->enableSpring);
                    b2DistanceJoint_SetMotorSpeed(id, j->motorSpeed * inv);
                    b2DistanceJoint_SetMaxMotorForce(id, force);
                    b2DistanceJoint_EnableMotor(id, j->enableMotor);
                    break;
                }
                case JointType2D::Weld:
                    b2WeldJoint_SetLinearHertz(id, hertz);
                    b2WeldJoint_SetAngularHertz(id, hertz);
                    b2WeldJoint_SetLinearDampingRatio(id, damping);
                    b2WeldJoint_SetAngularDampingRatio(id, damping);
                    break;
            }
            b2Joint_WakeBodies(id);
        }
    }
    keys_.clear();  // component removed, entity destroyed
    for (const auto& [key, rec] : joints_)
        if (rec.seen != stepCounter_) keys_.push_back(key);
    std::sort(keys_.begin(), keys_.end());
    for (const std::uint64_t k : keys_) destroy_joint(k);
}

void Physics2D::read_joints(World& world) {
    const float ppm = settings_.pixelsPerMeter;
    for (auto& [key, rec] : joints_) {
        const Entity e = Entity::from_bits(key);
        Joint2D* j = world.alive(e) ? world.get<Joint2D>(e) : nullptr;
        if (!j || !b2Joint_IsValid(rec.joint)) continue;
        const b2Vec2 f = b2Joint_GetConstraintForce(rec.joint);
        j->reactionForce = {f.x * ppm, f.y * ppm};
        j->reactionTorque = b2Joint_GetConstraintTorque(rec.joint) * ppm * ppm;
        switch (rec.type) {
            case JointType2D::Revolute: j->angle = degrees(b2RevoluteJoint_GetAngle(rec.joint)); break;
            case JointType2D::Weld: {
                const float rel = b2RelativeAngle(b2Body_GetRotation(b2Joint_GetBodyB(rec.joint)),
                                                  b2Body_GetRotation(b2Joint_GetBodyA(rec.joint)));
                j->angle = degrees(wrap_pi(rel - rec.referenceAngle));
                break;
            }
            case JointType2D::Prismatic: j->translation = b2PrismaticJoint_GetTranslation(rec.joint) * ppm; break;
            case JointType2D::Distance: j->translation = b2DistanceJoint_GetCurrentLength(rec.joint) * ppm; break;
        }
    }
}

void Physics2D::step(World& world, float dt) {
    sync(world);

    // ---- 2. simulate (as jobs only when the step is big enough; the result is the same)
    const PhysicsJobThresholds bigStep = physics_job_thresholds();
    tasks_.wide = b2World_GetAwakeBodyCount(world_) >= bigStep.awakeBodies ||
                  b2World_GetCounters(world_).contactCount >= bigStep.contacts;
    b2World_Step(world_, dt, std::max(settings_.subSteps, 1));
    soft_.step(
        world, world_,
        [this](b2ShapeId s, Soft2DShapeInfo& info) {
            auto it = shapes_.find(shape_key(s));
            if (it == shapes_.end()) return false;
            info = {Entity::from_bits(it->second.entity), it->second.trigger, it->second.oneWay, it->second.seams};
            return true;
        },
        settings_.pixelsPerMeter, dt);

    // ---- 3. write back
    for (Entity e : order_) {
        auto it = bodies_.find(e.bits());
        if (it == bodies_.end() || !world.alive(e)) continue;
        writeback(world, e, it->second, world.get<RigidBody2D>(e));
    }
    read_joints(world);
    find_carriers();

    // ---- 4. events
    collect_events(world);
    for (std::uint64_t k : deadPrev_) shapes_.erase(k);
    deadPrev_ = std::move(deadNow_);
    deadNow_.clear();
}

// ------------------------------------------------------------- queries ----
namespace {
struct RayCtx {
    std::function<bool(b2ShapeId)> accept;
    b2ShapeId shape = b2_nullShapeId;
    b2Vec2 point{0, 0}, normal{0, 0};
    float fraction = 2.0f;
    bool hit = false;
};
float ray_cb(b2ShapeId shape, b2Vec2 point, b2Vec2 normal, float fraction, void* ctx) {
    auto* c = static_cast<RayCtx*>(ctx);
    if (!c->accept(shape)) return -1.0f;
    if (fraction < c->fraction) {
        c->fraction = fraction;
        c->shape = shape;
        c->point = point;
        c->normal = normal;
        c->hit = true;
    }
    return fraction;
}
struct OverlapCtx {
    std::function<void(b2ShapeId)> add;
};
bool overlap_cb(b2ShapeId shape, void* ctx) {
    static_cast<OverlapCtx*>(ctx)->add(shape);
    return true;
}
}  // namespace

std::optional<RaycastHit> Physics2D::raycast(World& world, Vec2 from, Vec2 to, const RaycastOptions& opt) {
    ensure_world(world);
    const float ppm = settings_.pixelsPerMeter;
    Vec2 d = to - from;
    float len = length(d);
    if (len < 1e-6f) return std::nullopt;
    RayCtx ctx;
    const b2Vec2 origin{from.x / ppm, from.y / ppm};
    ctx.accept = [&](b2ShapeId s) {
        bool trig = false;
        Entity e = entity_of(s, &trig);
        if (e.is_null() || !live(world, e)) return false;
        if (trig && opt.ignoreTriggers) return false;
        if (left_out(opt, e) || entity_or_ancestor_is(world, e, opt.ignore)) return false;
        if (b2Shape_TestPoint(s, origin)) return false;  // origin inside this collider: skip it
        return true;
    };
    b2QueryFilter qf = b2DefaultQueryFilter();
    qf.categoryBits = ~0ull;
    qf.maskBits = mask_bits(opt.mask);
    b2World_CastRay(world_, {from.x / ppm, from.y / ppm}, {d.x / ppm, d.y / ppm}, qf, ray_cb, &ctx);
    const std::optional<RaycastHit> soft = soft_.raycast(world, from, to, opt);
    if (!ctx.hit) return soft;
    RaycastHit h;
    h.entity = entity_of(ctx.shape);
    h.point = {ctx.point.x * ppm, ctx.point.y * ppm, 0.0f};
    h.normal = {ctx.normal.x, ctx.normal.y, 0.0f};
    h.distance = ctx.fraction * len;
    return soft && soft->distance < h.distance ? soft : h;
}

std::vector<RaycastHit> Physics2D::raycast_all(World& world, Vec2 from, Vec2 to, const RaycastOptions& opt) {
    std::vector<RaycastHit> out;
    ensure_world(world);
    const float ppm = settings_.pixelsPerMeter;
    Vec2 d = to - from;
    float len = length(d);
    if (len < 1e-6f || opt.maxHits <= 0) return out;
    const b2Vec2 origin{from.x / ppm, from.y / ppm};
    struct AllCtx {
        std::function<bool(b2ShapeId)> accept;
        std::vector<std::pair<b2ShapeId, RaycastHit>> hits;
        const Physics2D* self = nullptr;
        float ppm = 1.0f, len = 1.0f;
    } ctx;
    ctx.self = this;
    ctx.ppm = ppm;
    ctx.len = len;
    ctx.accept = [&](b2ShapeId s) {
        bool trig = false;
        Entity e = entity_of(s, &trig);
        if (e.is_null() || !live(world, e)) return false;
        if (trig && opt.ignoreTriggers) return false;
        if (left_out(opt, e) || entity_or_ancestor_is(world, e, opt.ignore)) return false;
        if (b2Shape_TestPoint(s, origin)) return false;  // origin inside this collider: skip it
        return true;
    };
    auto cb = [](b2ShapeId shape, b2Vec2 point, b2Vec2 normal, float fraction, void* user) -> float {
        auto* c = static_cast<AllCtx*>(user);
        if (!c->accept(shape)) return -1.0f;
        RaycastHit h;
        h.entity = c->self->entity_of(shape);
        h.point = {point.x * c->ppm, point.y * c->ppm, 0.0f};
        h.normal = {normal.x, normal.y, 0.0f};
        h.distance = fraction * c->len;
        c->hits.emplace_back(shape, h);
        return 1.0f;  // keep going: every shape along the segment
    };
    b2QueryFilter qf = b2DefaultQueryFilter();
    qf.categoryBits = ~0ull;
    qf.maskBits = mask_bits(opt.mask);
    b2World_CastRay(world_, origin, {d.x / ppm, d.y / ppm}, qf, cb, &ctx);
    std::vector<RaycastHit> soft;
    soft_.raycast_all(world, from, to, opt, soft);
    for (const RaycastHit& h : soft) ctx.hits.emplace_back(b2_nullShapeId, h);
    // A body with several fixtures is one entity: keep the nearest hit of each entity.
    std::stable_sort(ctx.hits.begin(), ctx.hits.end(),
                     [](const auto& a, const auto& b) { return a.second.distance < b.second.distance; });
    for (const auto& [shape, h] : ctx.hits) {
        bool dup = false;
        for (const RaycastHit& o : out) dup = dup || o.entity == h.entity;
        if (!dup) out.push_back(h);
    }
    if (out.size() > static_cast<std::size_t>(opt.maxHits)) out.resize(static_cast<std::size_t>(opt.maxHits));
    return out;
}

static std::vector<Entity> finish_overlap(std::vector<std::uint64_t>& bits, const World& world) {
    std::sort(bits.begin(), bits.end());
    bits.erase(std::unique(bits.begin(), bits.end()), bits.end());
    std::vector<Entity> out;
    for (std::uint64_t b : bits) {
        Entity e = Entity::from_bits(b);
        if (live(world, e)) out.push_back(e);
    }
    return out;
}

std::vector<Entity> Physics2D::overlap_circle(World& world, Vec2 center, float radius, std::int32_t mask) {
    ensure_world(world);
    const float ppm = settings_.pixelsPerMeter;
    b2Vec2 c{center.x / ppm, center.y / ppm};
    b2ShapeProxy proxy = b2MakeProxy(&c, 1, std::max(radius, 0.0f) / ppm);
    std::vector<std::uint64_t> bits;
    OverlapCtx ctx{[&](b2ShapeId s) {
        Entity e = entity_of(s);
        if (!e.is_null()) bits.push_back(e.bits());
    }};
    b2QueryFilter qf = b2DefaultQueryFilter();
    qf.categoryBits = ~0ull;
    qf.maskBits = mask_bits(mask);
    b2World_OverlapShape(world_, &proxy, qf, overlap_cb, &ctx);
    soft_.overlap_circle(world, center, radius, mask, bits);
    return finish_overlap(bits, world);
}

// ---- shape casts
// b2World_CastShape sweeps a proxy (a point cloud + radius) and reports, per shape, the fraction where the cores of
// the two shapes come `max(slop, radiusA + radiusB - slop)` apart. Taken literally that stops a box `slop` short of a
// wall and a circle `slop` inside it, so the proxies are built to land ON the surface (slop = Box2D's linear slop):
//   * a box is inset by slop and given a true corner radius of slop (rounded corners of 0.5 px at the default scale);
//   * every proxy reports a radius `slop` larger than its true one, which only moves Box2D's stop distance.
// Box2D reports a shape that touches or overlaps the sweep's start as a hit with fraction 0 and a zero normal, in any
// direction of travel. That is not what a caller wants: a box resting on the ground must still hit it when cast down,
// and must not when cast up. Those results are re-classified with an explicit distance query between the shape and the
// collider (see shape_cast_cb): inside by more than the skin -> skipped (like a ray starting inside a collider);
// touching -> a hit at distance 0, but only if the sweep moves towards the collider.
namespace {
constexpr float kCastSlop = 0.005f;  // B2_LINEAR_SLOP, meters (Box2D's constants.h is private)
constexpr float kCastSkin = 0.01f;   // meters: penetration at the start below this counts as touching, not overlapping
constexpr float kOverlapEps = 0.1f * kCastSlop;  // distance at/below which Box2D's own overlap query reports a hit

struct CastSizes {
    bool circle = true;
    float r = 0.0f;     // meters
    b2Vec2 half{0, 0};  // meters
};

b2ShapeProxy box_proxy(b2Vec2 half, b2Vec2 c, float inset, float radius) {  // the box shrunk by `inset`, plus a radius
    const float hx = std::max(half.x - inset, 0.0f), hy = std::max(half.y - inset, 0.0f);
    const b2Vec2 p[4] = {{c.x - hx, c.y - hy}, {c.x + hx, c.y - hy}, {c.x + hx, c.y + hy}, {c.x - hx, c.y + hy}};
    return b2MakeProxy(p, 4, radius);
}
b2ShapeProxy cast_proxy(const CastSizes& s, b2Vec2 c) {  // for b2World_CastShape (see above)
    return s.circle ? b2MakeProxy(&c, 1, s.r + kCastSlop) : box_proxy(s.half, c, kCastSlop, 2.0f * kCastSlop);
}
b2ShapeProxy probe_proxy(const CastSizes& s, b2Vec2 c) {  // the shape inset by the skin, true geometry
    return s.circle ? b2MakeProxy(&c, 1, std::max(s.r - kCastSkin, 0.0f)) : box_proxy(s.half, c, kCastSkin, 0.0f);
}
bool collider_proxy(b2ShapeId s, b2ShapeProxy& out) {  // local to the body
    switch (b2Shape_GetType(s)) {
        case b2_circleShape: {
            b2Circle c = b2Shape_GetCircle(s);
            out = b2MakeProxy(&c.center, 1, c.radius);
            return true;
        }
        case b2_capsuleShape: {
            b2Capsule c = b2Shape_GetCapsule(s);
            const b2Vec2 p[2] = {c.center1, c.center2};
            out = b2MakeProxy(p, 2, c.radius);
            return true;
        }
        case b2_polygonShape: {
            b2Polygon g = b2Shape_GetPolygon(s);
            out = b2MakeProxy(g.vertices, g.count, g.radius);
            return true;
        }
        case b2_segmentShape: {
            b2Segment g = b2Shape_GetSegment(s);
            const b2Vec2 p[2] = {g.point1, g.point2};
            out = b2MakeProxy(p, 2, 0.0f);
            return true;
        }
        default: return false;
    }
}

struct CastCtx {
    std::function<bool(b2ShapeId)> accept;
    b2ShapeProxy probe;
    b2Vec2 translation{0, 0};
    b2ShapeId shape = b2_nullShapeId;
    b2Vec2 point{0, 0}, normal{0, 0};
    float fraction = 2.0f;
};
float shape_cast_cb(b2ShapeId shape, b2Vec2 point, b2Vec2 normal, float fraction, void* ctx) {
    auto* c = static_cast<CastCtx*>(ctx);
    if (!c->accept(shape)) return -1.0f;
    if (fraction <= 0.0f) {  // Box2D's "initial overlap" marker: touching or overlapping at the start
        b2DistanceInput in{};
        if (!collider_proxy(shape, in.proxyA)) return -1.0f;
        in.proxyB = c->probe;
        in.transformA = b2Body_GetTransform(b2Shape_GetBody(shape));
        in.transformB = b2Transform_identity;
        in.useRadii = true;
        b2SimplexCache cache{};
        const b2DistanceOutput d = b2ShapeDistance(&in, &cache, nullptr, 0);
        if (d.distance <= kOverlapEps) return -1.0f;  // inside the collider: skipped, like a ray starting inside it
        // touching: only a collider the sweep moves towards blocks it (normal points from the collider to the shape)
        if (b2Dot(c->translation, d.normal) >= -1e-4f * b2Length(c->translation)) return -1.0f;
        point = d.pointA;
        normal = d.normal;
        fraction = 0.0f;
    }
    if (fraction < c->fraction) {
        c->fraction = fraction;
        c->shape = shape;
        c->point = point;
        c->normal = normal;
    }
    return fraction;
}
}  // namespace

std::optional<RaycastHit> Physics2D::shape_cast(World& world, const CastShape& shape, Vec2 from, Vec2 to,
                                                const RaycastOptions& opt) {
    ensure_world(world);
    const float ppm = settings_.pixelsPerMeter;
    const Vec2 d = to - from;
    const float len = length(d);
    if (!std::isfinite(len) || len < 1e-6f) return std::nullopt;
    CastSizes s;
    s.circle = shape.kind == CastShape::Kind::Circle;
    s.r = std::max(shape.radius, 0.0f) / ppm;
    s.half = {std::max(shape.size.x, 0.0f) * 0.5f / ppm, std::max(shape.size.y, 0.0f) * 0.5f / ppm};
    const b2Vec2 start{from.x / ppm, from.y / ppm};
    CastCtx ctx;
    ctx.probe = probe_proxy(s, start);
    ctx.translation = {d.x / ppm, d.y / ppm};
    ctx.accept = [&](b2ShapeId sh) {
        bool trig = false;
        Entity e = entity_of(sh, &trig);
        if (e.is_null() || !live(world, e)) return false;
        if (trig && opt.ignoreTriggers) return false;
        return !left_out(opt, e) && !entity_or_ancestor_is(world, e, opt.ignore);
    };
    b2QueryFilter qf = b2DefaultQueryFilter();
    qf.categoryBits = ~0ull;
    qf.maskBits = mask_bits(opt.mask);
    const b2ShapeProxy proxy = cast_proxy(s, start);
    b2World_CastShape(world_, &proxy, ctx.translation, qf, shape_cast_cb, &ctx);
    const std::optional<RaycastHit> soft = soft_.shape_cast(world, shape, from, to, opt);
    if (B2_IS_NULL(ctx.shape)) return soft;
    RaycastHit h;
    h.entity = entity_of(ctx.shape);
    h.point = {ctx.point.x * ppm, ctx.point.y * ppm, 0.0f};
    h.normal = {ctx.normal.x, ctx.normal.y, 0.0f};
    h.distance = ctx.fraction * len;
    return soft && soft->distance < h.distance ? soft : h;
}

std::vector<Entity> Physics2D::overlap_box(World& world, Rect box, std::int32_t mask) {
    ensure_world(world);
    const float ppm = settings_.pixelsPerMeter;
    b2Vec2 pts[4] = {{box.x / ppm, box.y / ppm},
                     {(box.x + box.w) / ppm, box.y / ppm},
                     {(box.x + box.w) / ppm, (box.y + box.h) / ppm},
                     {box.x / ppm, (box.y + box.h) / ppm}};
    b2ShapeProxy proxy = b2MakeProxy(pts, 4, 0.0f);
    std::vector<std::uint64_t> bits;
    OverlapCtx ctx{[&](b2ShapeId s) {
        Entity e = entity_of(s);
        if (!e.is_null()) bits.push_back(e.bits());
    }};
    b2QueryFilter qf = b2DefaultQueryFilter();
    qf.categoryBits = ~0ull;
    qf.maskBits = mask_bits(mask);
    b2World_OverlapShape(world_, &proxy, qf, overlap_cb, &ctx);
    soft_.overlap_box(world, box, mask, bits);
    return finish_overlap(bits, world);
}

// ------------------------------------------------------- direct control ----
void Physics2D::apply_impulse(World& world, Entity e, Vec3 impulse) {
    if (soft_.has(e)) return soft_.apply_impulse(world, e, impulse, settings_.pixelsPerMeter);
    auto it = bodies_.find(e.bits());
    if (it == bodies_.end() || it->second.type != BodyType::Dynamic) return;
    const float inv = 1.0f / settings_.pixelsPerMeter;
    b2Body_ApplyLinearImpulseToCenter(it->second.body, {impulse.x * inv, impulse.y * inv}, true);
    if (auto* rb = world.get<RigidBody2D>(e)) {
        b2Vec2 v = b2Body_GetLinearVelocity(it->second.body);
        rb->velocity = {v.x / inv, v.y / inv};
        it->second.lastVel = rb->velocity;
    }
}

void Physics2D::apply_force(World& world, Entity e, Vec3 force) {
    if (soft_.has(e)) return soft_.apply_force(world, e, force, settings_.pixelsPerMeter);
    auto it = bodies_.find(e.bits());
    if (it == bodies_.end() || it->second.type != BodyType::Dynamic) return;
    const float inv = 1.0f / settings_.pixelsPerMeter;
    b2Body_ApplyForceToCenter(it->second.body, {force.x * inv, force.y * inv}, true);
}

void Physics2D::set_velocity(World& world, Entity e, Vec3 velocity) {
    if (soft_.has(e)) return soft_.set_velocity(world, e, velocity);
    auto it = bodies_.find(e.bits());
    if (it == bodies_.end() || it->second.type == BodyType::Static) return;
    const float inv = 1.0f / settings_.pixelsPerMeter;
    b2Body_SetLinearVelocity(it->second.body, {velocity.x * inv, velocity.y * inv});
    b2Body_SetAwake(it->second.body, true);
    if (auto* rb = world.get<RigidBody2D>(e)) rb->velocity = {velocity.x, velocity.y};
    it->second.lastVel = {velocity.x, velocity.y};
}

bool Physics2D::is_touching(World& world, Entity e, Vec2 dir, float tolerance) {
    (void)world;
    float dl = std::sqrt(dir.x * dir.x + dir.y * dir.y);
    if (dl < 1e-6f) return false;
    dir = {dir.x / dl, dir.y / dl};
    if (soft_.has(e)) return soft_.is_touching(e, dir);
    // A rigid body can rest on a soft one, which is no Box2D contact.
    if (soft_.touched_from(e, dir)) return true;
    auto it = bodies_.find(e.bits());
    if (it == bodies_.end() || !it->second.enabled || !b2Body_IsValid(it->second.body)) return false;
    const float tol = tolerance / settings_.pixelsPerMeter;
    int cap = b2Body_GetContactCapacity(it->second.body);
    if (cap <= 0) return false;
    std::vector<b2ContactData> cd(static_cast<std::size_t>(cap));
    int n = b2Body_GetContactData(it->second.body, cd.data(), cap);
    for (int i = 0; i < n; ++i) {
        const b2ContactData& c = cd[std::size_t(i)];
        if (c.manifold.pointCount <= 0) continue;
        bool weAreA = B2_ID_EQUALS(b2Shape_GetBody(c.shapeIdA), it->second.body);
        b2Vec2 toOther = weAreA ? c.manifold.normal : b2Vec2{-c.manifold.normal.x, -c.manifold.normal.y};
        // 0.7 is exactly the old is_grounded2d threshold for dir = {0,-1}.
        if (toOther.x * dir.x + toOther.y * dir.y <= 0.7f) continue;
        float sep = c.manifold.points[0].separation;
        if (c.manifold.pointCount > 1) sep = std::min(sep, c.manifold.points[1].separation);
        if (sep <= tol) return true;
    }
    return false;
}

// --------------------------------------------------------------- debug ----
void Physics2D::debug_state(const World& world, Json& out) const {
    const float ppm = settings_.pixelsPerMeter;
    auto shape_json = [&](const LocalShape& s) {
        Json j = Json::object();
        j["kind"] = s.kind == LocalShape::Box ? "box" : (s.kind == LocalShape::Circle ? "circle" : "capsule");
        if (s.kind == LocalShape::Box)
            j["size"] = Json::array({s.half.x * 2 * ppm, s.half.y * 2 * ppm});
        else if (s.kind == LocalShape::Circle)
            j["radius"] = s.half.x * ppm;
        else
            j["size"] = Json::array({s.half.x * 2 * ppm, (s.half.y + s.half.x) * 2 * ppm});
        j["offset"] = Json::array({s.offset.x * ppm, s.offset.y * ppm});
        j["trigger"] = s.trigger;
        return j;
    };
    for (Entity e : world.entities()) {
        auto it = bodies_.find(e.bits());
        if (it != bodies_.end() && b2Body_IsValid(it->second.body)) {
            const Body& b = it->second;
            Json j = Json::object();
            j["entity"] = world.id_of(e);
            j["dimension"] = "2d";
            j["type"] = type_name(b.type);
            b2Vec2 p = b2Body_GetPosition(b.body);
            b2Vec2 v = b2Body_GetLinearVelocity(b.body);
            j["position"] = Json::array({p.x * ppm, p.y * ppm});
            j["rotation"] = degrees(b2Rot_GetAngle(b2Body_GetRotation(b.body)));
            j["velocity"] = Json::array({v.x * ppm, v.y * ppm});
            j["awake"] = b2Body_IsAwake(b.body);
            j["enabled"] = b.enabled;
            Json shapes = Json::array();
            for (const LocalShape& s : b.shapes) shapes.push_back(shape_json(s));
            j["shapes"] = shapes;
            out.push_back(j);
        }
        auto tt = tiles_.find(e.bits());
        if (tt != tiles_.end()) {
            Json j = Json::object();
            j["entity"] = world.id_of(e);
            j["dimension"] = "2d";
            j["type"] = "static";
            j["kind"] = "tilemap";
            j["position"] = Json::array({tt->second.pos.x, tt->second.pos.y});
            j["shapeCount"] = tt->second.shape_count();
            j["shapedCells"] = tt->second.shapedCells.size();  // cells whose tile collides with tileShapes
            j["boxesBuilt"] = tt->second.boxesBuilt;
            j["fullScans"] = tt->second.fullScans;
            out.push_back(j);
        }
    }
    soft_.debug_state(world, out);
}

void Physics2D::debug_shapes(const World& world, std::vector<Physics::DebugShape>& out) const {
    const float ppm = settings_.pixelsPerMeter;
    for (Entity e : world.entities()) {
        auto it = bodies_.find(e.bits());
        if (it != bodies_.end() && b2Body_IsValid(it->second.body) && it->second.enabled) {
            const Body& b = it->second;
            b2Transform xf = b2Body_GetTransform(b.body);
            float rotDeg = degrees(b2Rot_GetAngle(xf.q));
            for (const LocalShape& s : b.shapes) {
                b2Vec2 c = b2TransformPoint(xf, {s.offset.x, s.offset.y});
                Vec3 center{c.x * ppm, c.y * ppm, 0.0f};
                if (s.kind == LocalShape::Circle) {
                    out.push_back({Physics::DebugShape::Circle,
                                   center,
                                   {s.half.x * 2 * ppm, s.half.x * 2 * ppm, 0},
                                   rotDeg,
                                   s.trigger});
                } else if (s.kind == LocalShape::Box) {
                    out.push_back({Physics::DebugShape::Box,
                                   center,
                                   {s.half.x * 2 * ppm, s.half.y * 2 * ppm, 0},
                                   rotDeg,
                                   s.trigger});
                } else {
                    out.push_back({Physics::DebugShape::Box,
                                   center,
                                   {s.half.x * 2 * ppm, (s.half.y + s.half.x) * 2 * ppm, 0},
                                   rotDeg,
                                   s.trigger});
                }
            }
        }
        auto tt = tiles_.find(e.bits());
        if (tt != tiles_.end()) {
            for (const TileBody::Box& box : tt->second.boxes)
                if (box.alive)
                    out.push_back(
                        {Physics::DebugShape::Box,
                         {tt->second.pos.x + box.rect.center().x, tt->second.pos.y + box.rect.center().y, 0.0f},
                         {box.rect.w, box.rect.h, 0.0f},
                         0.0f,
                         false});
            // A shaped tile shows the box around each of its pieces (the debug view has no polygon).
            for (const auto& [cell, sc] : tt->second.shapedCells)
                for (const TileBody::ShapedPiece& sp : sc.pieces)
                    out.push_back({Physics::DebugShape::Box,
                                   {tt->second.pos.x + sp.rect.center().x, tt->second.pos.y + sp.rect.center().y, 0.0f},
                                   {sp.rect.w, sp.rect.h, 0.0f},
                                   0.0f,
                                   false});
        }
    }
    soft_.debug_shapes(world, out);
}

bool Physics2D::sleeping(Entity e) const {
    const auto it = bodies_.find(e.bits());
    return it != bodies_.end() && it->second.type == BodyType::Dynamic && b2Body_IsValid(it->second.body) &&
           !b2Body_IsAwake(it->second.body);
}

void Physics2D::origin_shifted(World& world, Vec3 offset) {
    if (!inited_ || B2_IS_NULL(world_)) return;
    soft_.origin_shifted();  // World::rebase has moved the points with the entities
    const float inv = 1.0f / settings_.pixelsPerMeter;
    const b2Vec2 off{offset.x * inv, offset.y * inv};
    // SetTransform leaves a sleeping body asleep and wakes nothing around it (unlike a gameplay teleport, which wakes the
    // bodies touching it): every body moves, so nothing needs waking and the contacts stay as they are.
    for_each_in_order(bodies_, [&](Body& b) {
        if (B2_IS_NULL(b.body) || !b2Body_IsValid(b.body)) return;
        const b2Vec2 p = b2Body_GetPosition(b.body);
        b2Body_SetTransform(b.body, {p.x - off.x, p.y - off.y}, b2Body_GetRotation(b.body));
        b.lastB2Pos = b2Body_GetPosition(b.body);
        if (world.alive(b.e))
            b.lastPos = world_pose(world, b.e).position;  // what the next sync compares the Transform with
    });
    for_each_in_order(tiles_, [&](TileBody& tb) {
        if (B2_IS_NULL(tb.body) || !b2Body_IsValid(tb.body) || !world.alive(tb.e)) return;
        const WorldPose pose = world_pose(world, tb.e);
        b2Body_SetTransform(tb.body, {pose.position.x * inv, pose.position.y * inv}, b2MakeRot(radians(pose.rotZ)));
        tb.pos = pose.position;
    });
    // A joint pinned to the world holds the world point `connectedAnchor`, which moved with the origin: the static ground
    // stays at Box2D's origin, so the joint's anchor on it moves instead, and the joint is not rebuilt.
    for (auto& [key, rec] : joints_) {
        if (B2_IS_NULL(rec.joint) || !b2Joint_IsValid(rec.joint)) continue;
        const Entity e = Entity::from_bits(key);
        if (!world.alive(e)) continue;
        const Joint2D* j = world.get<Joint2D>(e);
        auto itB = bodies_.find(key);
        if (!j || !j->connected.is_null() || itB == bodies_.end()) continue;
        const b2Vec2 la = b2Joint_GetLocalAnchorA(rec.joint);
        b2Joint_SetLocalAnchorA(rec.joint, {la.x - off.x, la.y - off.y});
        rec.shape = joint_shape_hash(*j, world_pose(world, e), WorldPose{}, ground_, itB->second.body);
    }
}

}  // namespace fa::detail
