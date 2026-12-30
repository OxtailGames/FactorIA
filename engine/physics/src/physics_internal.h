// Private: the 2D (Box2D) and 3D (custom) back-ends behind fa::Physics.
#pragma once

#include <algorithm>
#include <array>
#include <cstdint>
#include <functional>
#include <map>
#include <set>
#include <memory>
#include <span>
#include <string>
#include <string_view>
#include <utility>
#include <unordered_map>
#include <unordered_set>
#include <vector>

#include "box2d/box2d.h"
#include "broadphase3d.h"
#include "fa/core/features.h"
#include "fa/physics/physics.h"
#include "fa/scene/mesh_displacement.h"
#include "fa/physics/snapshot.h"
#include "fa/physics/wheels.h"
#include "fa/scene/tilemap.h"
#include "heightfield3d.h"
#include "nav_grid.h"
#include "shape3d.h"
#include "soft2d.h"
#include "tile_shapes2d.h"

namespace fa::detail {

// Whether this build can have a 3D back-end at all: in a build that fixed its profile without Physics3D it is a compile-time
// false. Every use of the back-end from the files such a build keeps (physics.cpp, physics_snapshot.cpp) sits under
// `if constexpr (physics3d_possible())`, which is decided by the compiler whatever the optimisation level (a plain `if`
// folds only when the optimiser runs: an -O0 Debug link would still name Physics3D), so the linker drops detail::Physics3D
// with everything only it reaches (physics3d*.cpp, nav3d.cpp, shape3d.cpp, the broadphase, the heightfield, the inertia
// code). In a run-time profile the answer is "yes": the back-end exists or not by what Physics() saw when it was made.
constexpr bool physics3d_possible() { return !kFeaturesFixed || player_features().has(Feature::Physics3D); }

// Collision bits: category = 1 << clamp(layer, 0, 31); mask -1 = everything.
inline std::uint64_t category_bits(std::int32_t layer) { return 1ull << (layer < 0 ? 0 : (layer > 31 ? 31 : layer)); }
inline std::uint64_t mask_bits(std::int32_t mask) { return mask == -1 ? ~0ull : std::uint64_t(std::uint32_t(mask)); }

// An entity marked by World::destroy() is gone for physics at once (no body, no collisions, no query hits), although
// World::flush() only erases it at the end of the frame. Use this instead of World::alive() for anything physical.
constexpr Vec3 kIdentityAxes[3] = {{1, 0, 0}, {0, 1, 0}, {0, 0, 1}};
// Basis <-> world: v.x * ax0 + v.y * ax1 + v.z * ax2, and its transpose.
inline Vec3 frame_to_world(const Vec3* ax, Vec3 v) { return ax[0] * v.x + ax[1] * v.y + ax[2] * v.z; }
inline Vec3 world_to_frame(const Vec3* ax, Vec3 v) { return {dot(v, ax[0]), dot(v, ax[1]), dot(v, ax[2])}; }
// The unit quaternion of an orthonormal basis (its columns).
Quat quat_of(const Vec3* ax);
inline bool live(const World& world, Entity e) { return world.alive(e) && !world.pending_destroy(e); }

// World-space pose helpers (position, rotation about Z in degrees, scale) from World::world_matrix.
struct WorldPose {
    Vec3 position;
    float rotZ = 0.0f;  // degrees
    Vec3 scale{1, 1, 1};
    Vec3 axis[3] = {{1, 0, 0}, {0, 1, 0}, {0, 0, 1}};  // full rotation (3D): unit columns of the world matrix
};
WorldPose world_pose(const World& world, Entity e);
// True if `e` is `ignore` or one of its descendants (false when ignore is null).
bool entity_or_ancestor_is(const World& world, Entity e, Entity ignore);
// Whether RaycastOptions::only / without keep a query from seeing `e`.
inline bool left_out(const RaycastOptions& opt, Entity e) {
    if (!opt.only.is_null() && e != opt.only) return true;
    return !opt.without.empty() && std::binary_search(opt.without.begin(), opt.without.end(), e,
                                                      [](Entity a, Entity b) { return a.bits() < b.bits(); });
}

// ------------------------------------------------------------------ 2D ----
// Box2D's task system on fa::jobs (physics2d_tasks.cpp). Box2D splits a step into tasks (broad-phase pairs, contact
// update, constraint solver, body finalize, sensors); this runs them as jobs when `wide` is set and the pool has
// workers, and on the calling thread otherwise. The result is the same either way and for every thread count: Box2D
// merges what its workers wrote in bit sets (OR) and its solver colours constraints so that a block never shares a
// body with another, and the pieces are cut by item count only (kWorkers, minRange), never by the thread count.
class B2JobTasks {
public:
    // The worker count the Box2D world is made with: the most pieces one task is cut into. Fixed (not the pool's
    // size) so a world means the same on every machine; more threads than this are not used by physics.
    static constexpr int kWorkers = 4;
    // A step below physics_job_thresholds() (fa/physics/physics.h) runs on the calling thread: a job costs a few
    // microseconds and the solver's worker tasks spin while they wait for each other, which a small step never earns
    // back (docs/PERFORMANCE.md, "Physics on jobs").

    bool wide = false;  // set by Physics2D::step before b2World_Step
    static void* enqueue(b2TaskCallback* task, int itemCount, int minRange, void* taskContext, void* userContext);
    static void finish(void* userTask, void* userContext);
};

class Physics2D {
public:
    ~Physics2D();
    void init(const PhysicsSettings& s);
    void shutdown();
    void reset();
    void sync(World& world);
    void step(World& world, float dt);

    std::optional<RaycastHit> raycast(World& world, Vec2 from, Vec2 to, const RaycastOptions& opt);
    std::vector<RaycastHit> raycast_all(World& world, Vec2 from, Vec2 to, const RaycastOptions& opt);
    std::optional<RaycastHit> shape_cast(World& world, const CastShape& shape, Vec2 from, Vec2 to,
                                         const RaycastOptions& opt);
    std::vector<Entity> overlap_circle(World& world, Vec2 center, float radius, std::int32_t mask);
    std::vector<Entity> overlap_box(World& world, Rect box, std::int32_t mask);
    void apply_impulse(World& world, Entity e, Vec3 impulse);
    void apply_force(World& world, Entity e, Vec3 force);
    void set_velocity(World& world, Entity e, Vec3 velocity);
    bool is_grounded(World& world, Entity e, float tolerance) { return is_touching(world, e, {0, -1}, tolerance); }
    bool is_touching(World& world, Entity e, Vec2 dir, float tolerance);
    bool has_body(Entity e) const { return bodies_.count(e.bits()) != 0 || soft_.has(e); }
    bool sleeping(Entity e) const;
    static bool pre_solve(b2ShapeId a, b2ShapeId b, b2Manifold* m, void* ctx);
    void debug_state(const World& world, Json& out) const;
    void debug_shapes(const World& world, std::vector<Physics::DebugShape>& out) const;
    // The world's origin moved (World::rebase ran): every Box2D body moves by -offset (world units; Box2D works in metres) with its
    // sleeping state, velocity and contacts kept (physics2d.cpp).
    void origin_shifted(World& world, Vec3 offset);
    // The snapshot (fa/physics/snapshot.h; physics2d_snapshot.cpp). An Image is only made and freed by these two.
    struct Image;
    static Image* make_image();
    static void delete_image(Image* image);
    static const World* image_world(const Image& image);  // null: taken before the first step
    static std::size_t image_bytes(const Image& image);
    void capture(Image& out);
    Result<void> can_restore(const Image& image);  // what restore() would refuse
    Result<void> restore(const Image& image);      // an error changes nothing
    void hash_state(class StateHasher& out);

private:
    struct LocalShape {
        enum Kind { Box, Circle, Capsule } kind = Box;
        Vec2 offset;  // meters, body space
        Vec2 half;    // box half extents / (radius, halfHeight of capsule axis) in meters
        bool trigger = false;
    };
    struct Body {
        Entity e;
        std::string id;
        b2BodyId body = b2_nullBodyId;
        std::uint64_t hash = 0;
        BodyType type = BodyType::Static;
        bool hasRigid = false;
        bool enabled = true;
        Vec3 lastPos;           // world position as last written / observed
        float lastRotZ = 0.0f;  // world rotation (degrees) as last written / observed
        Vec2 lastVel;           // component velocity as last written back
        float lastAngVel = 0.0f;
        b2Vec2 lastB2Pos{0, 0};
        float lastB2Angle = 0.0f;
        std::vector<LocalShape> shapes;
        float contAngle = 0.0f;  // continuous (unwrapped) body angle, radians
        std::uint64_t seen = 0;
        // Moving platforms: a dynamic body resting on a kinematic one is carried by it. `carrier` is
        // that kinematic body (null = none, found after each step), `carryVel` the platform velocity (meters / s) added to
        // the body in the last step: RigidBody2D.velocity of a rider is relative to its platform, as in 3D.
        Entity carrier;
        b2Vec2 carryVel{0, 0};
    };
    struct ShapeInfo {
        std::uint64_t entity = 0;
        bool trigger = false;
        bool oneWay = false;
        // A tile box with sides that lie against the solid tiles of ANOTHER Tilemap (a chunk border): bit 0 = -x, 1 = +x, 2 = +y,
        // 3 = -y. pre_solve drops the contacts that push along such a side (update_tile_seams).
        std::uint8_t seams = 0;
    };

    static std::uint64_t shape_key(b2ShapeId id) {
        return std::uint64_t(std::uint32_t(id.index1)) | (std::uint64_t(id.generation) << 32) |
               (std::uint64_t(id.world0) << 48);
    }
    void ensure_world(World& world);
    b2WorldId make_box2d_world();
    void destroy_body(Body& b);
    void destroy_tile_body(std::uint64_t key);
    void register_shape(b2ShapeId s, Entity e, bool trigger, bool oneWay, std::vector<std::uint64_t>* keys = nullptr);
    void sync_entity(World& world, Entity e, RigidBody2D* rb, Collider2D* col);
    void build_body(World& world, Body& b, RigidBody2D* rb, Collider2D* col, const WorldPose& pose);
    void sync_tilemaps(World& world);
    void sync_joints(World& world);  // Joint2D components <-> Box2D joints
    void read_joints(World& world);  // reaction force, angle and translation back into the components
    void destroy_joint(std::uint64_t key);
    void push_state(World& world, Entity e, Body& b, RigidBody2D* rb);
    void apply_carry(World& world);  // riders follow their platform (before the step)
    void find_carriers();            // which kinematic body each dynamic body rests on (after the step)
    void writeback(World& world, Entity e, Body& b, RigidBody2D* rb);
    void collect_events(World& world);
    Entity entity_of(b2ShapeId s, bool* trigger = nullptr) const;
    Entity entity_of_alive(const World& world, b2ShapeId s, bool* trigger) const;

    // The colliders of one Tilemap: static boxes, ONE decomposition of the solid cells whatever the edits that led to it
    // (every row cut into its maximal runs, identical runs of consecutive rows stacked), so a long floor is one box with no
    // seam. `boxAt` says which box holds each cell (id + 1, 0 = none): an edit finds the boxes it touches without a scan.
    struct TileBody {
        Entity e;
        std::string id;
        b2BodyId body = b2_nullBodyId;
        std::uint64_t hash = 0;  // layout: size, tileSize, scale, solidTiles. A change rebuilds the whole body.
        TilemapStamp stamp;      // the array the boxes were built from (fa/scene/tilemap.h): same stamp = same tiles
        int cols = 0;            // grid size the colliders were built for
        int rows = 0;
        std::vector<int> solid;  // sorted solid tile indices (whole cells; a tile with tileShapes is not in it)
        // Tiles that collide with their own shapes (Tilemap.tileShapes) instead of the whole cell, sorted by tile. Empty on an
        // isometric map. A cell with one of them has its pieces in `shapedCells`, outside the merged boxes.
        std::vector<ShapedTile> shaped;
        struct ShapedPiece {
            b2ShapeId shape = b2_nullShapeId;
            std::uint64_t key = 0;
            Rect rect;  // AABB relative to the map's position (debug)
        };
        struct ShapedCell {
            int raw = -1;  // the tile value (flags included) the pieces were made for: a flag changes where they lie
            std::vector<ShapedPiece> pieces;
        };
        std::map<int, ShapedCell>
            shapedCells;              // by cell (row * cols + col); ordered, so a build is the same every time
        std::size_t shapedCount = 0;  // live pieces in shapedCells
        bool capNoted = false;        // kMaxTileColliderShapes was reached and said so
        bool sliverNoted = false;     // a piece the transform flattened was dropped and said so
        struct Box {
            int c0 = 0, c1 = 0, r0 = 0, r1 = 0;  // cells, both ends included
            b2ShapeId shape = b2_nullShapeId;
            std::uint64_t key = 0;  // shape_key(shape)
            Rect rect;  // AABB relative to the map's position (for debug: the map may move after the box was made)
            std::uint8_t seams = 0;  // ShapeInfo::seams as last set by update_tile_seams
            bool alive = false;
        };
        std::vector<Box> boxes;                // by id; a removed box stays (alive = false) until its id is reused
        std::vector<std::uint32_t> freeBoxes;  // ids to reuse, last removed first
        std::vector<std::uint32_t>
            boxAt;  // cols x rows (4 bytes per cell): id + 1 of the box holding the cell, 0 = none
        Vec3 pos;
        float rotZ = 0;
        bool ortho =
            false;  // an orthogonal map: its cells are the squares tw x th (world units, scaled) from `pos` (top-left, +y up)
        bool active = true;  // the body is enabled (the entity is active in the hierarchy)
        float tw = 0, th = 0;
        std::uint64_t seen = 0;
        int fullScans = 0;            // times every cell had to be compared (no edit list explained the change)
        std::int64_t boxesBuilt = 0;  // boxes made since the body was made, the first build included
        std::size_t shape_count() const { return boxes.size() - freeBoxes.size() + shapedCount; }
    };
    // Makes the box of cells c0..c1 x r0..r1 (one diamond per cell on an isometric map) and returns its id.
    std::uint32_t add_tile_box(TileBody& tb, const Tilemap& tm, const WorldPose& pose, int c0, int c1, int r0, int r1);
    void remove_tile_box(TileBody& tb, std::uint32_t id);
    // The cells with a tile that has tileShapes: makes, replaces or removes their pieces so they match the map. `cells` are
    // the cells that may have changed, sorted and unique (`all`: every cell). Returns whether any piece changed.
    bool update_shaped_cells(TileBody& tb, const Tilemap& tm, const TilemapSize& size, const WorldPose& pose,
                             const std::vector<int>& cells, bool all);
    void add_shaped_cell(TileBody& tb, const Tilemap& tm, const WorldPose& pose, int cell, int raw,
                         const ShapedTile& st);
    void remove_shaped_cell(TileBody& tb, std::map<int, TileBody::ShapedCell>::iterator it);
    // Brings the boxes of `tb` to the map now: `cells` are the cells that may have changed solidity (`all`: every cell).
    // Boxes that come out the same are kept, with their contacts. Returns whether any box changed.
    bool update_tile_boxes(TileBody& tb, const Tilemap& tm, const TilemapSize& size, const WorldPose& pose,
                           std::vector<int>& cells, bool all);

    // A Joint2D as built in Box2D. `shape` is what forces a rebuild (type, bodies, anchors, axis, collideConnected); `tuning`
    // (limits, motor, spring, length) is applied to the live joint when it changes.
    struct JointRec {
        b2JointId joint = b2_nullJointId;
        std::uint64_t shape = 0, tuning = 0;
        JointType2D type = JointType2D::Revolute;
        float referenceAngle = 0.0f;  // relative body angle when the joint was made (radians): joint angle 0
        float restLength = 0.0f;      // distance joints: the anchors' distance when the joint was made (meters)
        std::uint64_t seen = 0;
    };

    PhysicsSettings settings_;
    bool inited_ = false;
    b2WorldId world_ = b2_nullWorldId;
    B2JobTasks tasks_;                 // the Box2D world holds a pointer to it: Physics2D is never moved
    b2BodyId ground_ = b2_nullBodyId;  // static body at the origin: the other end of a Joint2D with no `connected`
    const World* lastWorld_ = nullptr;
    std::unordered_map<std::uint64_t, JointRec> joints_;  // by the entity that owns the Joint2D
    std::unordered_set<std::uint64_t> jointWarned_;       // entities whose broken Joint2D was already reported
    std::unordered_map<std::uint64_t, Body> bodies_;
    std::unordered_map<std::uint64_t, TileBody> tiles_;
    // Per Tilemap entity: a hash and the step it was last used. `seen` lets the sweep drop the entries of a Tilemap that is gone
    // although it never had a body (an entry of a Tilemap with a body goes with its TileBody).
    struct TileNote {
        std::uint64_t hash = 0;
        std::uint64_t seen = 0;
    };
    // The hash of the tileShapes whose problems were last logged, so a bad polygon is said once, not every frame.
    std::unordered_map<std::uint64_t, TileNote> tileShapeNoted_;
    // The layout hash (hash_tilemap_layout) of a Tilemap that was found to have no collision: while it is the same, the
    // solidTiles and tileShapes are not read and parsed again every step.
    std::unordered_map<std::uint64_t, TileNote> tileNoBody_;
    // Chunk borders (update_tile_seams): a Tilemap cut into chunks, one Tilemap entity each, has a seam at every border: the corner
    // of a box that ends there is a ghost vertex that catches a body sliding along the flat floor. A box side that lies against
    // solid tiles of another tilemap is marked in ShapeInfo::seams and pre_solve drops the contacts that push along it.
    void update_tile_seams();
    std::uint64_t seamSig_ =
        0;                     // what the last update_tile_seams looked at: when it is the same, nothing is recomputed
    bool seamsInUse_ = false;  // some box has a seam: pre_solve looks for them
    std::unordered_map<std::uint64_t, ShapeInfo> shapes_;
    std::vector<std::uint64_t> deadNow_, deadPrev_;
    std::uint64_t stepCounter_ = 0;
    Soft2D soft_;  // SoftBody2D bodies, solved after b2World_Step (soft2d.h)
    Vec2 lastGravity_{1e30f, 1e30f};
    std::vector<Entity> order_;  // entity iteration order of the last sync (for stable debug output)
    // Box2D's ids and its wake order follow the order of our calls, and a restored hash map need not iterate as the
    // original did: every walk that makes such calls goes by key. keys_ keeps its storage, so no step allocates.
    std::vector<std::uint64_t> keys_;
    template <class Map, class Fn>
    void for_each_in_order(Map& map, Fn fn) {
        keys_.clear();
        for (const auto& entry : map) keys_.push_back(entry.first);
        std::sort(keys_.begin(), keys_.end());
        for (const std::uint64_t k : keys_) fn(map.find(k)->second);
    }
};

// ------------------------------------------------------------------ 3D ----
// The id of a contact point's feature (Physics3D::Contact::ids): three small numbers mixed into one that is never 0 (FNV-1a
// steps). Pure integer arithmetic: the same on every platform.
inline std::uint32_t mix_id(std::uint32_t a, std::uint32_t b, std::uint32_t c = 0) {
    std::uint32_t h = 2166136261u;
    for (const std::uint32_t v : {a, b, c}) {
        h = (h ^ v) * 16777619u;
        h ^= h >> 15;
    }
    return h != 0 ? h : 1u;
}

// Islands: indices that belong together. The root of a set is its smallest index, so the result never depends on the
// order the links were made in.
struct UnionFind {
    std::vector<std::size_t> p;
    UnionFind() = default;
    explicit UnionFind(std::size_t n) { reset(n); }
    void reset(std::size_t n) {  // n singletons (keeps the storage)
        p.resize(n);
        for (std::size_t i = 0; i < n; ++i) p[i] = i;
    }
    std::size_t find(std::size_t x) {
        while (p[x] != x) x = p[x] = p[p[x]];
        return x;
    }
    void unite(std::size_t a, std::size_t b) {
        a = find(a);
        b = find(b);
        if (a < b)
            p[b] = a;
        else if (b < a)
            p[a] = b;
    }
};

// Constraints sorted into groups that share no dynamic body, and the groups packed into chunks for the job threads. A
// group's solve writes only its own dynamic bodies and constraints (nothing it runs writes a static or kinematic body),
// so the groups give the same bits in any order and on any thread. The vectors are kept from step to step.
struct SolveGroups {
    static constexpr std::size_t kNone = static_cast<std::size_t>(-1);
    // One per constraint: the dynamic bodies it writes (kNone for a side no group owns; never both).
    std::vector<std::pair<std::size_t, std::size_t>> ends;

    // Groups `ends` over `bodies` bodies. false when they make less than two chunks (nothing to share between threads).
    bool split(std::size_t bodies);
    // fn(first, last) for every group, on the job threads: its constraints (indices into `ends`), in ascending order.
    void run(std::string_view name, const std::function<void(const std::size_t*, const std::size_t*)>& fn) const;
    // Is there a pool to share the work with?
    static bool threads();

private:
    UnionFind sets_;
    std::vector<std::size_t> groupOf_;    // by root body: its group
    std::vector<std::size_t> itemGroup_;  // by constraint
    std::vector<std::size_t> start_;      // the first entry of order_ of each group, and one past the last
    std::vector<std::size_t> order_;      // the constraints, group by group
    std::vector<std::size_t> chunks_;     // the first group of each chunk, and one past the last
};

struct Physics3DTestAccess;  // the manifold tests call collide() on hand-made bodies

// The collider of a VoxelVolume's box cover (voxel_collider.cpp): one ShapeData per chunk (its own triangles and BVH) under one
// ShapeData of parts, so an edit builds the shapes of the chunks that changed and nothing else.
struct VoxelChunkTris {
    std::uint32_t version = 0;              // VoxelChunkMesh::version the part was made from
    std::shared_ptr<const ShapeData> part;  // null: the chunk holds nothing solid
};
struct VoxelShape {
    std::uint64_t volumeId = 0;  // VoxelVolumeInfo::id and epoch: another one starts every chunk again
    std::uint32_t epoch = 0;
    std::uint64_t seen = 0;  // the sync that last found the entity
    std::vector<VoxelChunkTris> chunks;
    std::shared_ptr<ShapeData>
        whole;  // the parts of the chunks, one object for the life of the entry (a stable shape for the body)
    std::shared_ptr<const ShapeData> data;  // `whole`, or null when nothing is solid
    std::string problem;
    std::uint64_t rebuilds = 0;   // chunks whose boxes were read again, over the life of the entry
    std::uint64_t bvhBuilds = 0;  // chunk shapes (triangles and BVH) built, over the life of the entry
};
// What one voxel_shape call changed, in the volume's local space: the box of the chunks whose shape was made again.
struct VoxelEdit {
    bool changed = false;
    Vec3 lo{0, 0, 0}, hi{0, 0, 0};
};

class Physics3D {
    friend struct Physics3DTestAccess;

public:
    // Drops the shapes made from the displaced mesh or the map at `path` (a file that changed); a displaced terrain's collider
    // asks its files again.
    void forget_reliefs(const std::string& path);
    std::size_t cached_shapes() const { return shapes_.size(); }  // the shared mesh and hull shapes
    void sync(World& world);                                      // bodies <-> components without simulating
    void init(const PhysicsSettings& s) { settings_ = s; }
    void reset();
    void step(World& world, float dt);
    void skip_step() { skipped_ = true; }  // see Physics::skip_step
    std::optional<RaycastHit> raycast(World& world, Vec3 origin, Vec3 dir, float maxDistance,
                                      const RaycastOptions& opt);
    std::vector<RaycastHit> raycast_all(World& world, Vec3 origin, Vec3 dir, float maxDistance,
                                        const RaycastOptions& opt);
    std::optional<RaycastHit> shape_cast(World& world, const CastShape& shape, Vec3 from, Vec3 to,
                                         const RaycastOptions& opt);
    bool is_touching(World& world, Entity e, Vec3 dir, float tolerance);
    bool sleeping(Entity e) const;
    void put_to_sleep(World& world, const std::vector<Entity>& entities);
    std::vector<Entity> overlap_sphere(World& world, Vec3 center, float radius, std::int32_t mask);
    // Tests and benchmarks: true makes every query test every body (the answer of the queries before they used the
    // broad phase) instead of the ones the tree returns. The answers are the same either way.
    void set_brute_force_queries(bool on) { bruteQueries_ = on; }
    // Tests: "" when the tree is complete (every enabled body with a shape owns a leaf, its payload is its index, its fat box
    // contains the body's bounds, the tree's structure holds), else what is wrong (every problem found, up to eight).
    // The queries rely on it after every sync, step and character move. checkBalance: see Broadphase3D::validate.
    std::string broadphase_problems(bool checkBalance = true) const;
    void apply_impulse(World& world, Entity e, Vec3 impulse);
    void apply_force(World& world, Entity e, Vec3 force);
    void apply_force_at_point(World& world, Entity e, Vec3 force, Vec3 worldPoint);
    void apply_torque(World& world, Entity e, Vec3 torque);
    void set_wheels(std::span<const WheelConstraint> wheels);  // physics3d_wheels.cpp
    void set_ignored_pairs(std::vector<std::pair<Entity, Entity>> pairs) { ignored_ = std::move(pairs); }
    const std::vector<WheelState>& wheel_states() const;
    void set_velocity(World& world, Entity e, Vec3 velocity);
    bool has_body(Entity e) const { return index_.count(e.bits()) != 0; }
    // Character controller: moves the capsule by `delta` with move-and-slide (see physics3d_character.cpp).
    std::optional<CharacterMoveResult> move_character(World& world, Entity e, Vec3 delta);
    // Why the entity's Collider3D / Joint3D / CharacterController3D cannot be used ("" = fine); see Physics::problems3d.
    std::vector<std::string> problems() const;
    std::vector<std::string> joint_problems() const;  // the joints' part of problems(), in solve order (after sync)
    std::optional<Physics::JointFrame3D> joint_frame(const World& world, Entity e) const;  // physics3d_joints.cpp
    // Dynamic bodies that overlap a static collider now (syncs first). With `onlyNew` the bodies not checked before.
    std::vector<StartOverlap> start_overlaps(World& world, bool onlyNew);
    // ---- navigation (nav3d.cpp): NavMesh3D components <-> baked grids
    void nav_update(World& world, bool allowBake);
    Result<std::vector<NavBakeStats>> nav_bake(World& world, const std::string& mesh);
    Result<NavPath> nav_find_path(World& world, Vec3 from, Vec3 to, const NavPathOptions& options);
    Result<std::vector<NavPath>> nav_find_paths(World& world, const std::vector<NavPathQuery>& queries);
    std::vector<NavCell> nav_cells(World& world, std::size_t maxCells);
    std::vector<NavLinkDraw> nav_links(World& world);
    Json nav_info(World& world);
    void debug_state(const World& world, Json& out) const;
    void debug_shapes(const World& world, std::vector<Physics::DebugShape>& out) const;
    // The world's origin moved (World::rebase ran: the Transforms are already shifted): moves every position the 3D world keeps by
    // -offset, so bodies, contacts, joints, the broad phase and the navigation grids agree with the Transforms again and nothing
    // wakes, rebuilds or re-bakes (physics3d_origin.cpp).
    void origin_shifted(World& world, Vec3 offset);
    // The snapshot (fa/physics/snapshot.h; physics3d_snapshot.cpp): everything a step leaves for the next one. Image holds
    // every member that carries state; test_snapshot_members.cpp fails when a member is added without saying where it goes.
    struct Image;
    static Image* make_image();
    static void delete_image(Image* image);
    static const World* image_world(const Image& image);
    static std::size_t image_bytes(const Image& image);
    void capture(Image& out) const;
    void restore(const Image& image);
    void hash_state(class StateHasher& out) const;

private:
    static constexpr int kMaxPts = 4;  // contact points of a manifold (reduced to at most 4: see reduce_manifold)
    struct Body {
        Entity e;
        std::string id;
        std::uint64_t seq = 0;  // creation order
        BodyType type = BodyType::Static;
        bool hasRigid = false;
        bool hasShape = false;
        bool trigger = false;
        bool enabled = true;
        float mass = 1.0f, invMass = 1.0f;
        float gravityScale = 1.0f, damping = 0.0f, angDamping = 0.0f;
        float friction = 0.4f, restitution = 0.0f;
        std::int32_t layer = 0, mask = -1;
        std::uint64_t group = 0;  // hash of Collider3D.noCollideGroup (0 = none): the same group never collides
        // Shape: Box and Sphere have their own exact code; Capsule, Convex, Mesh and Heightfield go through the convex cores
        // of shape3d.h (`general()`).
        enum class Kind { Box, Sphere, Capsule, Convex, Mesh, Heightfield } kind = Kind::Box;
        bool general() const { return kind >= Kind::Capsule; }
        Vec3 half{0.5f, 0.5f,
                  0.5f};       // box half extents along its own axes (scaled); capsule / convex / mesh: bounding box
        float radius = 0.5f;   // sphere / capsule radius (scaled)
        float segHalf = 0.0f;  // capsule: half the length of the straight part, along the entity's local Y (scaled)
        Vec3 gscale{1, 1, 1};  // convex / mesh: per-axis scale of the model's vertices
        Vec3 lcenter;          // convex / mesh: centre of the model's bounding box (scaled, entity axes)
        std::shared_ptr<const ShapeData> data;  // convex hull cloud / mesh BVH, shared by all colliders of one mesh
        // heightfield: this body's own copy of the grid (heightfield3d.h); half / lcenter are the box around it
        std::shared_ptr<HeightfieldShape> hf;
        Vec3 rot[3] = {{1, 0, 0}, {0, 1, 0}, {0, 0, 1}};  // the entity's world rotation (any shape; joints use it)
        Vec3 localScale{1, 1, 1};                         // the entity's world scale (joint anchors are scaled with it)
        std::vector<std::uint64_t>
            noCollide;              // seq of bodies joined to this one by a joint that forbids their collision
        bool jointed = false;       // has a Joint3D: always a rotating rigid body
        bool startChecked = false;  // the start-overlap check ran for this body
        float carry = 0.0f;         // fraction of a sub-step's move left undone because of too many impacts
        float chainDrag = 0.0f;     // > 0 for a body of a joint chain (three or more jointed dynamic bodies)
        bool posed = false;      // jointed to another dynamic body: joint errors are removed by position (by_position)
        float jointDrag = 1.0f;  // RigidBody3D.chainDrag: the extra velocity damping (1/s) of that body in a chain
        int iterations = 8;      // solver iterations per sub-step for the constraints of this body
        bool navObstacle = false;  // Collider3D.navObstacle: blocks NavMesh3D cells instead of being baked into them
        bool navWalkable =
            false;  // Collider3D.navWalkable: its top surface is walkable on the NavMesh3D wherever it is now
        bool character = false;  // CharacterController3D: kinematic capsule moved by move_character
        float stepOffset = 0.3f, slopeLimit = 45.0f, skin = 0.02f;  // character controller
        bool carriedByPlatforms = true, applyWeight = true;         // character controller: see CharacterController3D
        float charMass = 70.0f, pushStrength = 1.0f;
        Entity support;  // character: the body it stood on after its last move (null = airborne)
        float pendingTurn =
            0.0f;             // character: yaw (degrees) a turning platform gave it this step, written to the Transform
        std::string problem;  // why the collider is ignored ("" = none)
        std::string meshName;  // convex / mesh: Collider3D.mesh
        // Box frame in world space: the entity's world rotation. Exactly the identity (and `rotated` false, which
        // selects the exact axis-aligned code paths) unless the box is turned.
        Vec3 ax[3] = {{1, 0, 0}, {0, 1, 0}, {0, 0, 1}};
        bool rotated = false;
        // Rotation dynamics: a dynamic box (or rigid sphere) without lockRotation is turned by contacts. `orient` is the
        // authority between steps (the Transform is written from it; `lastEuler` is what was written, so a different Transform
        // value means gameplay turned the body and `orient` is re-read from it). `parentAx` is the parent's world rotation
        // `lastEuler` is relative to: when the parent turns, `orient` turns with it, without a trip through the angles.
        // invI = inverse inertia, body frame.
        bool rotDyn = false;
        bool rotDirty = false;  // orientation changed this step: Transform.rotation must be rewritten
        Vec3 parentAx[3] = {{1, 0, 0}, {0, 1, 0}, {0, 0, 1}};
        bool originDirty =
            false;  // the box turned about an offset collider centre: the entity origin must be rewritten
        Quat orient;
        Vec3 lastEuler;
        Vec3 invI;
        float rollMu = -1.0f;  // rolling resistance of a rolling sphere (replaces friction); < 0 = not rolling
        Vec3 localOffset;      // collider offset (scaled, in the entity's own axes)
        Vec3 offset;           // collider offset in world axes (scaled, rotated with the entity)
        Vec3 center;           // collider center (world)
        // RigidBody3D.centerOfMass of a body physics turns: the offset of its centre of mass from `center`, in the
        // entity's own axes (scaled) and in world axes. Both zero otherwise, and then com() is `center` itself.
        Vec3 localCom, comW;
        bool hasCom = false;
        Vec3 inertiaScale{1, 1, 1};  // RigidBody3D.inertiaScale, as used
        std::uint32_t wheels = 0;    // wheel constraints that have this body as their chassis in this step
        Vec3 com() const { return hasCom ? center + comW : center; }
        Vec3 vel;
        Vec3 force;
        Vec3 torque;  // N*m about the centre, world axes; applied (and cleared) by the next step like `force`
        Vec3 angVel, lastAngVel;  // deg/s
        bool rollWithMotion = true;
        Vec3 pendingCarry;                  // displacement of a teleported static/kinematic body, applied to its riders
        Vec3 lastPos, lastVel, lastCenter;  // gameplay-visible values last written / observed
        // Sleeping: a dynamic body (and every body linked to it by contacts) whose speed stayed tiny for kTimeToSleep stops
        // costing solver work and sends no events. Bodies that fell asleep together share `sleepGroup` and wake together.
        bool asleep = false;
        bool moved =
            false;  // gameplay teleported or created this body since the last step: it wakes whatever it now touches
        bool boxStale =
            false;  // sync changed what its box in the broad phase is made from: the next step covers it again
        float sleepTime = 0.0f;
        std::uint64_t sleepGroup = 0;
        // Only under a character with a Ragdoll: that character (the bits of its Ragdoll entity, 0 = none) and whether this
        // is one of the ragdoll's bodies, which do not collide with the rest of their character (its capsule, what it
        // holds) and do collide with the bodies of a copy that has the same noCollideGroup.
        std::uint64_t doll = 0;
        bool dollPart = false;
        bool limp = false;  // the capsule or collider of a character gone limp: not enabled, and the character stays
        std::uint64_t seen = 0;
        int proxy = Broadphase3D::kNone;  // its leaf in Physics3D::bp_ (enabled bodies with a shape only)
        // On a bone (BoneAttachment): the animation places it, and it takes its velocity from the poses of two steps.
        bool held = false;
        std::uint64_t heldStep = 0;    // the step `heldCenter`, `heldQuat` and `heldStamp` are of (0 = none)
        std::uint64_t heldStamp = 0;   // what makes a change of pose a jump (see bone_stamp)
        Vec3 heldCenter;               // the collider's centre at that step's pose
        Quat heldQuat;                 // and its orientation
        Vec3 heldRawVel, heldRawSpin;  // the last speeds measured, also the ones taken for a jump
        // What a sleeping body's neighbours depend on: when any of it changes (a platform resized, disabled, made dynamic...)
        // the body and the bodies that touched it wake up.
        struct Sig {
            BodyType type;
            bool enabled, hasShape, trigger, rotDyn;
            float mass, gravityScale, radius;
            Vec3 half, offset, ax[3];
            std::int32_t layer, mask;
            std::uint64_t group;
            Kind kind;
            float segHalf;
            Vec3 gscale;
            const ShapeData* data;
            Vec3 com, inertiaScale;
            // Sizes come from the world matrix, whose column lengths wobble in the last bits when a body turns a hair:
            // that is not an edit. Compare them with a tolerance, everything else exactly.
            bool operator==(const Sig& o) const {
                auto near = [](Vec3 a, Vec3 b) {
                    return std::fabs(a.x - b.x) <= 1e-5f * std::max(1.0f, std::fabs(a.x)) &&
                           std::fabs(a.y - b.y) <= 1e-5f * std::max(1.0f, std::fabs(a.y)) &&
                           std::fabs(a.z - b.z) <= 1e-5f * std::max(1.0f, std::fabs(a.z));
                };
                return type == o.type && enabled == o.enabled && hasShape == o.hasShape && trigger == o.trigger &&
                       rotDyn == o.rotDyn && mass == o.mass && gravityScale == o.gravityScale &&
                       std::fabs(radius - o.radius) <= 1e-5f * std::max(1.0f, radius) && near(half, o.half) &&
                       near(offset, o.offset) && ax[0] == o.ax[0] && ax[1] == o.ax[1] && ax[2] == o.ax[2] &&
                       layer == o.layer && mask == o.mask && group == o.group && kind == o.kind &&
                       std::fabs(segHalf - o.segHalf) <= 1e-5f * std::max(1.0f, segHalf) && near(gscale, o.gscale) &&
                       data == o.data && near(com, o.com) && inertiaScale == o.inertiaScale;
            }
        };
        Sig sig() const {
            return {type,
                    enabled,
                    hasShape,
                    trigger,
                    rotDyn,
                    mass,
                    gravityScale,
                    radius,
                    // (a heightfield's height range follows its edits, which wake only the bodies near them: see sync)
                    kind == Kind::Heightfield ? Vec3{half.x, 0.0f, half.z} : half,
                    offset,
                    {ax[0], ax[1], ax[2]},
                    layer,
                    mask,
                    group,
                    kind,
                    segHalf,
                    gscale,
                    data.get(),
                    localCom,
                    inertiaScale};
        }
    };
    struct Contact {
        bool hit = false;
        Vec3 normal;         // from a to b
        float depth = 0.0f;  // > 0 penetrating; may be slightly negative within margin
        Vec3 point;
        // Manifold (collide(..., manifold = true)): up to kMaxPts points of a face contact, a capsule lying flat or a box on
        // a mesh. depths[i] < 0 = still apart. ids[i] names the geometric feature that made the point (a corner of the
        // clipped face, an end of a capsule...) and stays the same while the contact slides, so the solver gives the point
        // the impulse the same feature carried in the previous sub-step. 0 = no feature (single-point contacts).
        int n = 0;
        Vec3 pts[kMaxPts];
        float depths[kMaxPts] = {};
        std::uint32_t ids[kMaxPts] = {};
    };
    using PairKey = std::pair<std::uint64_t, std::uint64_t>;  // body seq numbers, lo < hi
    struct PairState {
        Entity a, b;
        bool trigger = false;
        // The indices of the two bodies (a < b) in bodies_ when the pair was recorded: valid while `layout` equals
        // Physics3D::layoutGen_ (the bodies shifted since otherwise). Lets a step keep the pairs of two sleeping bodies
        // without looking each of them up.
        std::uint32_t ia = 0, ib = 0, layout = 0;
    };
    // One manifold prepared for the rigid-body solver (see Physics3D::step).
    struct RigidContact {
        std::size_t ia, ib;
        PairKey key;
        Vec3 n;
        Vec3 ca, cb;  // body centres when built (to track the translation done by the position pass)
        float mu = 0.0f;
        int carrier = 0;  // 1: a is the kinematic platform carrying b; 2: the other way round
        int count = 0;
        float omega = 1.0f;  // relaxation of the per-point updates (see build_rigid_contact)
        struct Pt {
            Vec3 ra, rb;
            Vec3 la, lb;  // ra, rb in the frame of each body (they turn with it during the position pass)
            std::uint32_t id = 0;
            float depth = 0.0f, kn = 1.0f, target = 0.0f, jn = 0.0f;
            Vec3 jt;
        } pt[kMaxPts];
    };
    // The records and working storage of step(). The vectors live here (not on the stack of step) so that a step that has
    // seen its biggest scene allocates nothing for them: each is cleared or assigned, never freed. (The job system, the
    // events handed to the world and a growing scene still allocate; physics3d_alloc tests count what is left.)
    struct JointLink {  // a joint seen from the bodies it joins (kNoBody: the world)
        std::size_t a, b;
        bool motor;
    };
    struct RigidHit {  // a manifold the pair scan found
        std::size_t i, k;
        bool low;  // found from its higher body (see Physics3D::step, "collect")
        Contact c;
    };
    struct PairRec {  // an overlapping pair the events scan found
        std::size_t i, k;
        bool low;
        PairKey key;
        bool was, trig;
        PairState st;
        Contact c;
    };
    struct Begin {  // a pair that began touching this step
        PairKey key;
        PairState st;
        Contact c;
    };
    using PairList = std::vector<std::pair<PairKey, PairState>>;
    // The vectors a step reuses so a step allocates nothing. They only grow: after a scene of thousands of bodies they
    // keep that capacity until the physics world is destroyed (docs/PERFORMANCE.md, "Physics on jobs").
    struct JointState;
    struct JointFix {  // b = kNoBody: the joint holds to the world
        JointState* joint;
        std::size_t a, b;
    };
    struct StepScratch {
        std::vector<JointLink> jlinks;
        std::unordered_set<std::uint64_t> joinTargets;  // sync: bodies another entity's Joint3D is attached to
        UnionFind chains, islands;
        std::vector<int> chainSize, carrier;
        std::vector<float> mostInvMass, leastInvMass;  // of each jointed group, by its root
        std::vector<char> inJoint, charCarried, inScope, loaded, isMover, isSpecial, supported, hold, ready;
        std::vector<std::size_t> carriable, riders, toiBodies, movers, special, groupOf, root;
        std::vector<std::size_t> boneBodies;  // the bodies on bones that take a velocity in this step
        std::vector<Vec3> disp;  // all zero between uses (an island zeroes its members' entries when it is done)
        std::vector<float> reach, fastest, speeds;
        std::vector<int> size, restless;
        std::vector<RigidContact> rigid, held;
        std::vector<RigidContact*> passContacts;  // iterate: what still has iterations left, in the lists' order
        std::vector<JointState*> passJoints;
        SolveGroups solveGroups;
        std::vector<JointFix> fixes;  // the joints of a position pass, with their bodies
        std::vector<char> capped;
        std::vector<std::uint64_t> playGroups;
        std::vector<std::vector<std::size_t>> groups;  // the islands of a sub-step (the first `groupCount` are in use)
        std::vector<std::vector<RigidHit>> hitParts;
        std::vector<std::vector<PairRec>> pairParts;
        std::vector<RigidHit*> lowHits;
        std::vector<PairRec*> lowPairs;
        std::vector<Begin> begins;
        std::vector<std::pair<std::size_t, std::size_t>> links;  // touching awake dynamic bodies: they sleep together
        std::vector<std::uint32_t> liveRow;
        std::vector<std::size_t> liveRows, liveExtra, liveMerged;
        PairList thawed, resting, merged;
    };
    StepScratch sc_;

    static Contact collide(const Body& a, const Body& b, float margin, bool manifold = false);
    // Capsule / convex / mesh pairs (physics3d_shapes.cpp).
    static Contact collide_general(const Body& a, const Body& b, float margin, bool manifold);
    static Contact mesh_contact(const Body& mesh, const Body& other, float margin, bool manifold);
    // A convex shape against a heightfield (physics3d_heightfield.cpp); normal from the field to `other`.
    static Contact heightfield_contact(const Body& field, const Body& other, float margin, bool manifold);
    // Wakes the sleeping bodies near the part of `field` that an edit changed (model-space cell rectangle and heights).
    void wake_near_edit(const Body& field, const HeightfieldEdit& edit);
    // The same for a VoxelVolume body: the box (local space of the volume) of the chunks whose collider was made again.
    void wake_near_voxel_edit(const Body& volume, const VoxelEdit& edit);
    static Contact core_contact(const Core& A, const Core& B, float margin);
    static Contact tri_contact(const Core& tri, const Core& other, float margin);
    static void add_capsule_points(const Body& a, const Body& b, Contact& c);
    static Core core_of(const Body& b);
    static void aabb(const Body& b, Vec3& lo, Vec3& hi);
    static float bound_radius(const Body& b);
    // The same for a body that turns: about its centre of mass, which swings the shape a little further.
    static float turning_bound(const Body& b) { return bound_radius(b) + 2.0f * length(b.comW); }
    static float min_half_extent(const Body& b);
    static bool ray_vs_body(const Body& b, Vec3 origin, Vec3 d, float limit, float& tOut, Vec3& nOut);
    static bool ray_candidate(const World& world, const Body& b, const RaycastOptions& opt, std::uint64_t qmask);
    static bool ray_body(const Body& b, Vec3 origin, Vec3 dir, float maxT, float& t, Vec3& normal);
    static void sphere_box(const Body& box, const Body& sph, float margin, Contact& out);
    static void box_box_sat(const Body& a, const Body& b, float margin, Contact& out, bool manifold);
    static void face_manifold(const Body& ref, int refAxis, Vec3 refNormal, const Body& inc, int refOwner,
                              Contact& out);
    // Stores the n candidate points (any number) in c: near-duplicates merged and at most kMaxPts kept, chosen by a rule that
    // depends only on the points (deepest, farthest from it, the two that span the most area), never on a thread or an
    // address, and tolerant of float noise so the same contact keeps the same points from one step to the next.
    static void reduce_manifold(Contact& c, const Vec3* pts, const float* depths, const std::uint32_t* ids, int n);
    static bool sweep(Body& mover, Vec3 disp, Vec3 moverSpin, Body& target, Vec3 targetSpin, float& tHit);
    // How far the far end of a box travels when it turns by `spin` (rad, world axes): |spin| times its bounding radius.
    static float turning_reach(const Body& b, Vec3 spin) {
        // (about a centre of mass off the collider's centre, the far end travels further)
        return b.kind != Body::Kind::Sphere || b.hasCom ? length(spin) * (bound_radius(b) + length(b.comW)) : 0.0f;
    }
    static bool filters_pass(const Body& a, const Body& b);
    static void refresh_frame(Body& b);
    static void turn_by(Body& b, Vec3 radians);  // rotate the orientation directly (position-level correction)
    static void integrate_orient(Body& b, float seconds);
    // World inverse inertia times v: R * diag(invI) * R^T * v. Zero for bodies contacts cannot turn. Inline, as the two
    // pushes below: the joint solver calls them for every row of every iteration, from three source files.
    static Vec3 inv_inertia_mul(const Body& b, Vec3 v) {
        if (!b.rotDyn) return {};
        // (a sphere's collision frame is the world's; an inertia that differs between its axes turns with it)
        const Vec3* ax = b.kind == Body::Kind::Sphere && b.inertiaScale != Vec3{1, 1, 1} ? b.rot : b.ax;
        return frame_to_world(ax, world_to_frame(ax, v) * b.invI);
    }
    static Vec3 point_velocity(const Body& b, Vec3 r);
    void solve_pair(Body& a, Body& b, const Contact& c, float h, float& impact, bool carried, bool positional);
    static bool build_rigid_contact(const Body& a, const Body& b, std::size_t ia, std::size_t ib, const Contact& c,
                                    float h, int carrier, float& impact, RigidContact& out);
    // Soft contacts (Box2D v3's "soft step"): a constraint softened to a spring-damper of the given frequency, so a stack
    // takes its weight without the solver having to be exact. The coefficients of one softness (see make_soft).
    struct Soft {
        float biasRate = 0.0f, massScale = 1.0f, impulseScale = 0.0f;
    };
    static Soft make_soft(float hertz, float dampingRatio, float h);
    // One velocity pass over a manifold (all its points together). mode 0: rigid constraints (a time-of-impact stop);
    // 1: soft ones that push a penetration out through the velocity, which the sub-step's motion turns into a position
    // change; 2: the relax pass after the motion, which takes that speed out again.
    static void correct_position(std::vector<Body>& bodies, const RigidContact& rc);
    static void solve_manifold(std::vector<Body>& bodies, RigidContact& rc, int mode, float h, const Soft& soft,
                               const Soft& softStatic);
    // The passes `from`..`iterations` of the pass lists, group by group on the job threads; false = not worth it (the
    // caller goes on with its sweep).
    bool solve_in_groups(int from, int iterations, int mode, float h, const Soft& soft, const Soft& softStatic);
    static Aabb3 tight_box(const Body& b) {
        Aabb3 box;
        aabb(b, box.lo, box.hi);
        return box;
    }
    // The bodies (indices, ascending) a query for `box` must test: the tree's answer, or every body in brute-force mode.
    void query_candidates(const Aabb3& box, std::vector<std::uint32_t>& out) const;
    // Makes the tree complete after sync changed bodies (leaves for new bodies, renumbered payloads, boxes of what moved).
    void bp_sync_update();
    void cover_body(const Body& b);  // makes b's fat box contain its bounds now (a character that moved between steps)
    bool bruteQueries_ = false;
    bool bpDirty_ = false;  // sync created, removed or changed a body: bp_reconcile() must run
    void bp_reconcile();    // one leaf per enabled body with a shape, payloads = current indices (after every sync)
    void wake(Body& b);     // b and everything that fell asleep with it
    void wake_touching(std::uint64_t seq);  // the bodies that touched body `seq` after the previous step

    PhysicsSettings settings_;
    std::vector<Body> bodies_;     // sorted by seq (creation order)
    std::uint32_t layoutGen_ = 1;  // changes whenever bodies_ is renumbered (a body destroyed, the world changed)
    // The bodies a step's stages visit instead of every body (see Physics3D::step): indices ascending. Sleeping and static
    // bodies are in none of the lists that drive the pair scans, the integration and the write-back, so a world with a big
    // sleeping pile steps like the awake bodies alone.
    struct Rows {
        std::vector<std::size_t> awake;  // enabled, not static, not asleep
        std::vector<char> isAwake;       // per body: in `awake`
        std::vector<std::size_t>
            movedStatic;                      // static bodies gameplay placed this step (they wake what they now touch)
        std::vector<std::size_t> moved;       // every body with `moved` set
        std::vector<std::size_t> stale;       // bodies whose broad-phase box must be covered again
        std::vector<std::size_t> platforms;   // kinematic bodies with a velocity (not characters)
        std::vector<std::size_t> characters;  // enabled characters
        std::vector<std::size_t> bigAsleep;   // sleeping bodies too big for the island search through the tree
        float maxAsleepReach = 0.0f;          // the biggest bound radius among the other sleeping bodies
        bool anyAsleep = false;
        bool anyUnchecked = false;  // a body whose start-overlap check has not run
    };
    Rows rows_;
    bool awakeStale_ = true;     // `rows_.awake` must be rebuilt (a body woke up)
    bool chainsMarked_ = false;  // some body has chain iterations / drag from a previous step
    Broadphase3D bp_;  // fat boxes of the bodies with a shape; payload = index in bodies_ (renumbered every step)
    std::unordered_map<std::uint64_t, std::size_t> index_;  // entity bits -> index in bodies_
    std::vector<std::pair<Entity, Entity>> ignored_;        // set_ignored_pairs: derived from the world, not state
    std::uint64_t nextSeq_ = 1;
    Vec3 lastGravity_{1e30f, 1e30f, 1e30f};  // a changed scene gravity wakes every body
    const World* lastWorld_ = nullptr;
    std::uint64_t syncCounter_ = 0;  // stamps the bodies seen by one sync()
    std::uint64_t stepCounter_ = 0;
    // Pairs overlapping after the previous step: a flat vector sorted by key (body seq numbers, so scan order = key
    // order). Lookups are binary searches, iteration is key order (events come out in that order), and the vector
    // `touchingNext_` that the next step fills is swapped in, so no step allocates once the capacity has grown.
    std::vector<std::pair<PairKey, PairState>> touching_;
    std::vector<std::pair<PairKey, PairState>> touchingNext_;
    // The pairs whose two bodies are both asleep or static (and enabled, with a shape): nothing in them moves, so they keep
    // their state without anyone looking at them. Sorted by key like `touching_`, which holds all the other pairs. A pair
    // moves between the two vectors when a body wakes (`frozenDirty_`) or the bodies are renumbered (`frozenLayout_`), or
    // when the step finds both of its bodies at rest.
    std::vector<std::pair<PairKey, PairState>> frozen_;
    std::uint32_t frozenLayout_ = 0;  // layoutGen_ the indices cached in `frozen_` were checked at
    bool frozenDirty_ = false;        // a body woke up since: `frozen_` may hold a pair of it
    const PairState* touching_find(PairKey key) const {
        auto it =
            std::lower_bound(touching_.begin(), touching_.end(), key,
                             [](const std::pair<PairKey, PairState>& e, const PairKey& k) { return e.first < k; });
        return it != touching_.end() && it->first == key ? &it->second : nullptr;
    }
    // Warm start of the rigid-body solver: the accumulated impulses of each pair's contact points at the end of the
    // previous sub-step (world position and feature id of the point + normal impulse + friction impulse). Sorted by key (the order
    // the contacts are built in), at most kMaxPts points per pair, cleared without freeing its storage.
    struct WarmPt {
        Vec3 pos;
        std::uint32_t id = 0;
        float jn = 0.0f;
        Vec3 jt;
    };
    struct WarmEntry {
        PairKey key;
        int count = 0;
        WarmPt pt[kMaxPts];
    };
    std::vector<WarmEntry> warm_;
    const WarmEntry* warm_find(PairKey key) const {
        auto it = std::lower_bound(warm_.begin(), warm_.end(), key,
                                   [](const WarmEntry& e, const PairKey& k) { return e.key < k; });
        return it != warm_.end() && it->key == key ? &*it : nullptr;
    }
    // Strongest impact per pair during one step (lookup only, never iterated, so its order does not matter):
    // open addressing with linear probing; clear() keeps the slots and empties only the ones that were used (a list of
    // them), so a big table that grew once costs nothing per step afterwards.
    class ImpactMap {
    public:
        float& operator[](PairKey key) {
            if ((used_ + 1) * 2 > slots_.size()) grow();
            return slot_for(key).v;
        }
        const float* find(PairKey key) const {
            if (slots_.empty()) return nullptr;
            const std::size_t mask = slots_.size() - 1;
            for (std::size_t i = hash(key) & mask;; i = (i + 1) & mask) {
                if (!slots_[i].full) return nullptr;
                if (slots_[i].key == key) return &slots_[i].v;
            }
        }
        void clear() {
            for (const std::uint32_t i : usedSlots_) slots_[i].full = false;
            usedSlots_.clear();
            used_ = 0;
        }

    private:
        struct Slot {
            PairKey key{};
            float v = 0.0f;
            bool full = false;
        };
        static std::size_t hash(PairKey k) {
            std::uint64_t h = k.first * 0x9E3779B97F4A7C15ull;
            h ^= (k.second + 0x7F4A7C15ull) * 0xC2B2AE3D27D4EB4Full;
            return std::size_t(h ^ (h >> 29));
        }
        Slot& slot_for(PairKey key) {
            const std::size_t mask = slots_.size() - 1;
            std::size_t i = hash(key) & mask;
            while (slots_[i].full && slots_[i].key != key) i = (i + 1) & mask;
            if (!slots_[i].full) {
                slots_[i].full = true;
                slots_[i].key = key;
                slots_[i].v = 0.0f;
                usedSlots_.push_back(std::uint32_t(i));
                ++used_;
            }
            return slots_[i];
        }
        void grow() {
            std::vector<Slot> old = std::move(slots_);
            slots_.assign(old.empty() ? 64 : old.size() * 2, Slot{});
            usedSlots_.clear();
            used_ = 0;
            for (const Slot& s : old)
                if (s.full) slot_for(s.key).v = s.v;
        }
        std::vector<Slot> slots_;
        std::vector<std::uint32_t> usedSlots_;  // the slots with `full` set, in the order they were filled
        std::size_t used_ = 0;
    };
    ImpactMap impacts_;

    // ---- joints (physics3d_joints.cpp)
    // One axis of a sixDof joint as read from the component (angles in radians).
    // Up to six rows of one joint solved together: each a direction of the anchors' relative velocity (`lin`) or of the
    // relative turning (`ang`). factor_rows() makes and factors J W J^T; solve() gives the impulse per row.
    struct Rows6 {
        Vec3 lin[6]{}, ang[6]{};
        float lu[6][6]{};
        bool used[6]{};  // false: the rows before it already hold this one
        int n = 0;
        void add(Vec3 linear, Vec3 angular) {
            if (n < 6) lin[n] = linear, ang[n] = angular, ++n;
        }
        void solve(const float* rhs, float* x) const;
    };
    // A motor, limit or spring row solved while the joint's block (Rows6) stays as it is: `lin` and `ang` are the
    // impulse of one unit on the row together with what the block has to push back (`c` of each of its rows), and `k` the
    // rate that unit gives. Solved against the bare row instead, a long lever arm made the row and the block undo each
    // other sub-step after sub-step, ever harder.
    struct HeldRow {
        Vec3 lin, ang;
        float c[6]{};
        float k = 1.0f;
    };
    struct Dof {
        JointMotion3D motion = JointMotion3D::Locked;
        float lower = 0.0f, upper = 0.0f;
        float speed = 0.0f, maxForce = 0.0f;            // motor; maxForce 0 = none
        float hertz = 0.0f, ratio = 0.0f, rest = 0.0f;  // spring; hertz 0 = none
        bool operator==(const Dof&) const = default;
    };
    // Its row in the current sub-step and its accumulated impulses.
    struct DofRow {
        Vec3 dir;            // world: the direction of the row (B's joint axis, or the angular Jacobian)
        float value = 0.0f;  // position (m) or angle (rad)
        float rate = 1.0f;   // what a unit of angle rate is along `dir` (twist: cos(swing / 2))
        float k = 1.0f;
        Soft soft{};
    };
    struct DofImpulse {
        float lock = 0.0f, low = 0.0f, up = 0.0f, motor = 0.0f, spring = 0.0f;
        float total() const { return lock + low + up + motor + spring; }
    };
    struct JointState {
        Entity e, conn;
        std::uint64_t seqA = 0, seqB = 0;  // seqB 0 = the world
        std::size_t ia = 0, ib = 0;        // body indices for the current step
        Vec3 comA, comB;                   // the localCom of each body the anchors are counted from
        bool active = false;               // both bodies exist and the settings are usable
        JointType3D type = JointType3D::Hinge;
        bool useLimits = false, useMotor = false;
        float lower = 0.0f, upper = 0.0f, motorSpeed = 0.0f, maxTorque = 0.0f;  // radians, rad/s
        Vec3 anchorA, anchorB;  // local to each body (B: a world point when seqB == 0)
        Vec3 axisA, axisB;      // hinge axis in each body's local frame
        Vec3 refA, refB;        // hinge reference vector (angle 0) in each body's local frame
        Vec3 relCol[3];         // fixed: R_A^T R_B when the joint was created
        // What the state above was built from; any change rebuilds it from the poses the bodies have now.
        Vec3 sigAnchor, sigConnAnchor, sigAxis;
        bool sigAuto = true;
        // Accumulated impulses (warm start of the next sub-step).
        Vec3 pImp, aImp;
        float lowImp = 0.0f, upImp = 0.0f, motorImp = 0.0f;
        float damping = 0.0f;    // Joint3D.damping (1/s)
        float stallTime = 0.0f;  // seconds the motor has been unable to turn the joint
        bool live = false;       // solved this step (an awake dynamic body is involved)
        float angle = 0.0f;      // radians: the hinge angle, or the twist of a ball
        // Ball limits (radians; pi = free) and the distance joint's length and spring, as read from the component.
        float swing1 = kPi, swing2 = kPi, twistLower = -kPi, twistUpper = kPi;
        float wantedLength = 0.0f, hertz = 0.0f, ratio = 0.0f;
        bool spring = false;
        Vec3 sigSwingAxis;
        // The reference pose: A's rotation in B's frame, a distance joint's rest length, and Joint3D.reference as the
        // state holds it (`record`) and as the component was last seen holding it (`seenRecord`, `seenBody`).
        Quat rest;
        float restLength = 0.0f;
        float slideScale = 1.0f, lengthScale = 1.0f;  // what the owner's scale does to a slide and to a length
        std::vector<float> record;
        ArrayF32 seenRecord;
        Entity seenBody;
        bool built = false;
        bool stepped = false;      // solved since it was built: its anchors are the ones being simulated
        float translation = 0.0f;  // slider position / distance length (m)
        Vec3 swingB;               // ball: the elliptical cone's first direction, in B's frame
        float swingImp = 0.0f, twistLowImp = 0.0f, twistUpImp = 0.0f, rodImp = 0.0f, springImp = 0.0f;
        // Per sub-step cache (prepare_joints).
        Vec3 rA, rB, pBias, kinv[3], aw, t1, t2, fixBias;
        float kAxis = 1.0f;
        Vec3 n, s;  // slider / distance: the row's direction and B's lever arm
        float kLin = 1.0f, lengthError = 0.0f;
        Soft soft{};
        Vec3 swingJ, twistU;
        float swingGap = 0.0f, swingK = 1.0f, twistCos = 1.0f, twistK = 1.0f;
        bool swingOn = false, twistOn = false;
        bool hasB = false;
        std::string problem;  // why the joint is inactive or what in it cannot work ("" = none)
        std::uint64_t seen = 0;
        // sixDof: its three translations and three rotations, its axes in this body's frame and in the reference pose
        // in B's frame, what the owner's scale does to each translation, and where each one is.
        std::array<Dof, 6> dof{};
        std::array<DofRow, 6> row{};
        std::array<DofImpulse, 6> dofImp{};
        Vec3 frame[3], refAxis[3];
        Vec3 slide{1.0f, 1.0f, 1.0f}, position;
        bool speedDriven = false;  // a speed motor of an axis is driving
        // The orientation motor (ball, sixDof).
        Quat target, wokeTarget;
        float motorHertz = 0.0f, motorRatio = 0.0f;
        bool driveOn = false;
        Vec3 driveImp, driveError, driveKinv[3];
        Soft driveSoft{};
        float restTime = 0.0f;   // seconds the orientation motor has been where it can get
        float restError = 0.0f;  // how far from its target it was when that time began
        // sixDof: the joint axis `angle` is the twist about (Z, or the one of X and Y it turns about alone)
        int twistAxis = 2;
        // Breaking and the reaction: the impulses of a step, summed over its sub-steps (on A).
        float breakForce = 0.0f, breakTorque = 0.0f;
        bool broken = false;                            // Joint3D.broken when last seen
        Rows6 lock;                                     // the rows held exactly (hinge, slider, fixed, sixDof locks)
        HeldRow axisRow;                                // hinge, slider, distance: the motor and limit row
        HeldRow held[6];                                // sixDof: the rows of the axes that are not locked
        int lockAxis[6]{};                              // the axis (0..5) of each of its rows
        Vec3 corrP{}, corrL{}, carriedP{}, carriedL{};  // the correction part of the impulse, now and a step ago
        bool fresh = false;                             // built and not measured yet
        bool measured = false;                          // solved in this step
        float settling = 0.0f;                          // seconds of simulation left in which it does not break
        Vec3 sumP, sumL, dampImp;
    };
    std::map<std::uint64_t, JointState> joints_;  // by owner entity bits (lookup only: never iterate it to solve)
    // "No body" in the body-index links of a step's joints and islands: the joint holds to the world.
    static constexpr std::size_t kNoBody = static_cast<std::size_t>(-1);
    std::vector<JointState*> jointOrder_;  // solve order: by owner body seq, rebuilt by sync_joints
    void sync_joints(World& world, std::uint64_t stamp, const std::vector<Entity>& ents);
    void correct_joints(float h);  // position pass: move/turn the bodies so the joint anchors meet (no velocity added)
    static void correct_joint(JointState& j, Body& A, Body* B, float h);  // one joint of one of its passes
    bool prepare_joints(float h);                                         // false when no joint is active
    void solve_joints(float h, int iteration);                            // one pass over sc_.passJoints
    void solve_joint(JointState& j, int iteration, float h);
    void finish_joints(World& world, float dt);
    static void drop_impulses(JointState& j);
    static void build_joint(JointState& j, const Body& a, const Body* b, const Joint3D& jt);
    static void apply_reference(JointState& j, const Body& a, const Body* b, const Joint3D& jt);
    static void write_record(JointState& j, const Joint3D& jt);
    // A ball's swing cone and twist rows at one pose (a row that is off keeps zeros).
    struct BallRows {
        float angle = 0.0f;
        bool swingOn = false, twistOn = false;
        Vec3 swingJ, twistU;
        float swingGap = 0.0f, swingK = 1.0f, twistCos = 1.0f, twistK = 1.0f;
    };
    static BallRows ball_rows(const JointState& j, Vec3 axis, const Body& A, const Body* B);
    static void prepare_ball(JointState& j, const Body& A, const Body* B);
    // physics3d_sixdof.cpp: the sixDof joint, the orientation motor, the reaction of a step and breaking.
    static void read_sixdof(JointState& j, const Joint3D& jt);
    static void build_sixdof_frame(JointState& j, const Joint3D& jt);
    static void prepare_sixdof(JointState& j, const Body& A, const Body* B, float h);
    static void sixdof_angles(JointState& j, const Body& A, const Vec3* RB, DofRow* turns);
    static void warm_sixdof(JointState& j, Body& A, Body* B);
    void solve_sixdof(JointState& j, Body& A, Body* B, float h);
    static void prepare_drive(JointState& j, const Body& A, const Body* B, float h);
    static void solve_drive(JointState& j, Body& A, Body* B, float h);
    static void factor_rows(Rows6& rows, const Body& A, const Body* B, Vec3 leverA, Vec3 leverB);
    static HeldRow hold_row(const Rows6& rows, const Body& A, const Body* B, Vec3 leverA, Vec3 leverB, Vec3 lin,
                            Vec3 ang);
    // Applies `impulse` to a held row and writes what the block pushed back into the joint's accumulated impulses.
    static void push_held(JointState& j, Body& A, Body* B, Vec3 leverB, const HeldRow& row, float impulse);
    void carried_from_velocity(JointState& j, const Body& A, const Body* B);
    static void correction_impulse(const JointState& j, const Body& A, const Body* B, float h, Vec3& P, Vec3& L);
    void bound_joint_speeds();
    void measure_joints(float h, bool first, bool last);  // adds the ended sub-step's impulses to the step's reaction
    void finish_reaction(World& world, JointState& j, Joint3D& jt, float dt);

    // ---- wheels (physics3d_wheels.cpp; fa/physics/wheels.h)
    struct Wheel3D {
        WheelConstraint in, next;  // what is simulated, and what was handed over for the coming step
        std::string key;           // the wheel entity's id: the solve order
        Entity entity, chassisEntity;
        WheelState out;
        std::size_t input = 0;                                               // its entry in wheelInput_
        std::size_t chassis = kNoBody, partner = kNoBody, ground = kNoBody;  // partner: an index in wheels_
        int siblings = 1;                                                    // wheels of the same chassis
        std::size_t lock = kNoBody;  // its differential's other wheel, in wheels_
        float lambdaL = 0.0f;        // accumulated impulse of that differential
        // The wheel that carries the spin of the group this one turns with (spinPartner), in wheels_, and, on that
        // wheel, the group's inertia, spin without grip or brake, brake torque, grip's impulse moment and spin.
        std::size_t spin = kNoBody;
        float groupInertia = 0.0f, groupFree = 0.0f, groupBrake = 0.0f, groupReaction = 0.0f, groupOmega = 0.0f;
        bool usable = false, cast = false, hit = false, live = false;
        Vec3 planePoint, planeNormal;  // of the ground the step's cast found
        Vec3 ra, rb, n, f, s;          // lever arms from the two centres of mass, and the contact frame
        // The sub-step's rows: compression, spring and damper impulse per step, inverse masses, accumulated impulses.
        float x = 0.0f, spring = 0.0f, damping = 0.0f, kn = 0.0f, kf = 0.0f, ks = 0.0f;
        float lambdaN = 0.0f, lambdaF = 0.0f, lambdaS = 0.0f;
        float muLong = 0.0f, muLat = 0.0f, slopeLong = 1.0f, slopeLat = 1.0f, vgf = 0.0f, vgs = 0.0f;
        float omega = 0.0f, omegaFree = 0.0f;
        bool antiLock = false, traction = false;  // an aid limited the spin in a sub-step of this step
        Entity warmGround;
        Vec3 sumForce;
        float sumLoad = 0.0f, sumLong = 0.0f, sumLat = 0.0f;
        Vec3 groundCenter;  // the ground's pose when the wheel last stood on it: a change wakes the vehicle
        Vec3 groundRot[3];
    };
    std::vector<WheelConstraint> wheelInput_;
    bool wheelsHanded_ = false;
    std::vector<Wheel3D> wheels_;  // in id order
    std::vector<WheelState> wheelStates_;
    std::vector<std::pair<std::uint64_t, std::uint64_t>> wheelSeen_;    // (wheel, chassis) of wheelInput_ last step
    std::vector<std::pair<std::uint64_t, std::size_t>> wheelByEntity_;  // sorted: wheel entity -> index in wheels_
    std::vector<std::uint64_t> wheeledBodies_;                          // entity bits of the bodies with `wheels` > 0
    std::vector<std::uint32_t> wheelNear_;                              // the bodies a cast looks at
    void adopt_wheels(const World& world);
    void wheels_begin(const World& world);
    void cast_wheel(const World& world, Wheel3D& w, float dt);
    Vec3 ground_velocity(std::size_t ground, Vec3 point) const;
    float wheel_mass(const Wheel3D& w, Vec3 direction) const;
    void wheel_push(const Wheel3D& w, Vec3 impulse);
    void wheels_prepare(const World& world, Vec3 gravity, float dt, float h);
    void wheels_solve(float h);
    void wheel_differential(Wheel3D& w, float impulse, float h);
    static float wheel_spin(Wheel3D& w, float friction, float h);
    static void group_spin(Wheel3D& lead, float h);
    void wheels_sleep_links(float restSpeed);
    void wheels_end(float dt);
    void wheels_wake_near(const Aabb3& box);
    void wheels_origin_shifted(Vec3 offset);
    void wheels_reset();
    static Vec3 joint_velocity(const JointState& j, const Body& A, const Body* B);
    static void push_pair(const JointState& j, Body& A, Body* B, Vec3 impulse);
    void solve_slider(JointState& j, Body& A, Body* B, float h);
    static void solve_block(const JointState& j, Body& A, Body* B, Vec3 leverB, const float* target, float* x);
    static void lock_errors(JointState& j, const Body& A, const Body* B, Rows6& rows, float* off);
    static void correct_locked(const JointState& j, Body& A, Body* B, Vec3 rA, Vec3 rB, Vec3 move, const Rows6& turns,
                               const float* off, float h);
    // lower <= value <= upper along n: a slider's position, a distance joint's length, a translation of a sixDof.
    void solve_length_limits(JointState& j, Body& A, Body* B, float h, Vec3 n, const HeldRow& row, float value,
                             float lower, float upper, float& lowImp, float& upImp);
    void solve_distance(JointState& j, Body& A, Body* B, float h);
    // Only a dynamic body takes an impulse: nothing of a static or kinematic one would change, and the groups that share
    // it are solved on several threads (SolveGroups), so it is not even written.
    static void push_at(Body& b, Vec3 r, Vec3 impulse) {  // impulse at offset r from the centre
        if (b.type != BodyType::Dynamic) return;
        b.vel += impulse * b.invMass;
        b.angVel += inv_inertia_mul(b, cross(r, impulse)) * kRadToDeg;
    }
    static void push_ang(Body& b, Vec3 L) {  // pure angular impulse
        if (b.type == BodyType::Dynamic) b.angVel += inv_inertia_mul(b, L) * kRadToDeg;
    }

    // ---- shapes of meshes, shared by every collider of the same mesh
    std::map<std::string, std::uint32_t> idleReliefs_;  // syncs a displaced shape has had no body
    std::set<std::string> flatReliefs_;  // displaced keys that collide with the flat mesh, so a failure is said once
    struct ReliefName {
        std::string name, mesh, map;  // displacement::name_of, and the files it is made from
    };
    std::map<std::string, ReliefName> reliefNames_;  // by the fields, so that a step hashes nothing
    std::set<std::string> otherMeshReliefs_;         // Collider3D.mesh against MeshRenderer.mesh, warned
    bool stepped_ = false;  // a step ran since the last reset: a relief made now holds a step up
    bool warnedReliefStep_ = false;
    const std::string& relief_name(const displacement::Settings& settings);
    std::map<std::string, std::shared_ptr<ShapeData>> shapes_;
    std::uint64_t shapesLimitsGen_ = 0;  // World::import_limits_generation() the shapes of glTF files were read under
    // forget_reliefs calls, per file and in all: of the disk, not of the game, so a snapshot holds neither.
    std::unordered_map<std::string, std::uint64_t> reliefReloads_;
    std::uint64_t reliefReloadCount_ = 0;
    std::shared_ptr<const ShapeData> shape_data(World& world, const std::string& mesh, bool bvh, float meshError,
                                                std::string& problem, const MeshRenderer* displaced = nullptr);
    void prune_procedural_shapes(
        const World& world);  // drops the shapes of procedural meshes that were destroyed or updated
    // ---- VoxelVolume colliders (voxel_collider.cpp): one static mesh body per volume whose shape is made of one piece per chunk
    std::unordered_map<std::uint64_t, VoxelShape> voxelShapes_;  // entity bits -> shape
    // Entities warned about a Terrain3D that takes the collider -> the sync that last found both components (dropped when they go).
    std::unordered_map<std::uint64_t, std::uint64_t> voxelTerrainWarned_;
    std::uint64_t voxelRevision_ = 0;  // the last ShapeData::revision handed to a volume's shape
    // The shape of the volume on `e` (null when it has no solid cell or a problem: `problem` says why). `edit` says what was made again.
    std::shared_ptr<const ShapeData> voxel_shape(Entity e, VoxelVolume& volume, std::uint64_t stamp,
                                                 std::string& problem, VoxelEdit& edit);
    // ---- navigation
    struct NavState {
        Entity e;
        std::string id;
        NavMesh3D cfg;
        Vec3 position;  // world position of the entity (centre of the bounds)
        bool baked = false;
        bool attempted = false;
        bool stale = false;     // static colliders changed since the bake and autoBake is off
        std::uint64_t sig = 0;  // parameters + static colliders the bake was made from
        std::string error;      // why the last bake failed ("" = none)
        NavGrid grid;
        NavBakeStats stats;
        std::map<std::uint64_t, std::uint64_t>
            obstacleSig;  // obstacle / walkable body entity bits -> pose signature applied
        struct Link {
            Entity e;
            std::string id;
            Vec3 from, to;
            bool bidirectional = true;
            float cost = 0.0f;
            bool connected = false;
        };
        std::vector<Link> links;    // NavLink3D of the scene, ordered by entity id
        std::uint64_t linkSig = 0;  // what `links` was resolved from
        bool linksResolved = false;
    };
    std::map<std::uint64_t, NavState> navs_;  // by the NavMesh3D entity's bits
    std::vector<std::uint64_t> navOrder_;     // the same keys in the order the world listed the components
    static NavParams nav_params(const NavMesh3D& cfg, Vec3 position);
    Result<const NavState*> nav_pick_mesh(World& world, Vec3 from, const NavPathOptions& options);
    NavPath nav_search(const NavState& mesh, Vec3 from, Vec3 to, const NavPathOptions& options,
                       NavGrid::Scratch* scratch) const;
    std::uint64_t nav_signature(const NavState& n) const;
    bool nav_bake_one(World& world, NavState& n, std::string& error);
    void nav_apply_obstacles(NavState& n);
    void nav_apply_links(World& world, NavState& n);
    static std::uint64_t nav_obstacle_signature(const Body& b);
    void nav_raster(const Body& b, const NavParams& p, std::vector<NavEntry>& out) const;
    static bool nav_column(const Body& b, float x, float z, float yLo, float yHi, float cellHeight,
                           std::vector<NavSolid>& out);
    static bool nav_static_solid(const Body& b) {
        return b.enabled && b.hasShape && !b.trigger && !b.character && !b.navObstacle && b.problem.empty() &&
               b.type == BodyType::Static && !b.navWalkable;
    }
    float lastDt_ = 1.0f / 60.0f;  // the last step's dt (character pushes turn a move into a speed)
    bool skipped_ = false;         // skip_step() since the last step: the last poses of the bone bodies are too old
    CharacterMoveResult move_character_body(World& world, Body& b, Vec3 delta);
};

}  // namespace fa::detail
