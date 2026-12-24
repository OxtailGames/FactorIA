// fa::Physics front-end: delegates to the 2D (Box2D) and 3D (custom) back-ends.
#include "fa/physics/physics.h"

#include <string_view>

#include "fa/core/features.h"
#include "physics_internal.h"
#include "physics_snapshot.h"

namespace fa {

namespace detail {
WorldPose world_pose(const World& world, Entity e) {
    Mat4 m = world.world_matrix(e);
    WorldPose p;
    p.position = {m.at(3, 0), m.at(3, 1), m.at(3, 2)};
    auto col_len = [&](int c) {
        return std::sqrt(m.at(c, 0) * m.at(c, 0) + m.at(c, 1) * m.at(c, 1) + m.at(c, 2) * m.at(c, 2));
    };
    p.scale = {col_len(0), col_len(1), col_len(2)};
    p.rotZ = degrees(det::atan2(m.at(0, 1), m.at(0, 0)));
    for (int c = 0; c < 3; ++c) {
        const float l = p.scale[c];
        if (l > 1e-9f) p.axis[c] = {m.at(c, 0) / l, m.at(c, 1) / l, m.at(c, 2) / l};
    }
    return p;
}
}  // namespace detail

namespace detail {
bool entity_or_ancestor_is(const World& world, Entity e, Entity ignore) {
    if (ignore.is_null()) return false;
    for (int depth = 0; !e.is_null() && depth < 256; ++depth) {
        if (e == ignore) return true;
        e = world.parent(e);
    }
    return false;
}
}  // namespace detail

namespace {
// Whether this build can have a 3D back-end at all: in a build that fixed its profile without Physics3D it is a compile-time
// false. Every use of the back-end below sits under `if constexpr (physics3d_possible())`, which is decided by the compiler
// whatever the optimisation level (a plain `if` folds only when the optimiser runs: an -O0 Debug link would still name
// Physics3D), so the linker drops detail::Physics3D with everything only it reaches (physics3d*.cpp, nav3d.cpp, shape3d.cpp,
// the broadphase, the heightfield, the inertia code). In a run-time profile the answer is "yes": the back-end exists or not by
// what Physics() saw when it was made.
constexpr bool physics3d_possible() { return !kFeaturesFixed || player_features().has(Feature::Physics3D); }

// Frees the 3D back-end. In a playable build `delete` is not even named (the pointer is always null there), so the destructor of
// Physics3D is not reachable from ~Physics either.
struct Delete3D {
    void operator()(detail::Physics3D* p) const {
        if constexpr (physics3d_possible()) delete p;
    }
};

// What every 3D entry point answers when the player has no 3D physics (nav_* return it as their Result).
Error no_physics3d(std::string_view what) {
    return feature_unavailable_error(what, Feature::Physics3D, std::string("the call to ") + std::string(what));
}
}  // namespace

struct Physics::Impl {
    PhysicsSettings settings;
    detail::Physics2D p2d;
    // Made by Physics() only when the profile has Physics3D (a run-time profile is read once, there); null in the slim player.
    std::unique_ptr<detail::Physics3D, Delete3D> p3d;
};

detail::Physics2D& PhysicsSnapshotAccess::backend2d(Physics& physics) { return physics.impl_->p2d; }

Physics::Physics() : impl_(std::make_unique<Impl>()) {
    if constexpr (physics3d_possible())
        if (feature_on(player_features(), Feature::Physics3D)) impl_->p3d.reset(new detail::Physics3D());
}
Physics::~Physics() = default;

void Physics::init(const PhysicsSettings& settings) {
    impl_->settings = settings;
    if (impl_->settings.pixelsPerMeter <= 0.0f) impl_->settings.pixelsPerMeter = 100.0f;
    if (impl_->settings.subSteps < 1) impl_->settings.subSteps = 1;
    impl_->p2d.init(impl_->settings);
    if constexpr (physics3d_possible())
        if (auto* p3 = impl_->p3d.get()) p3->init(impl_->settings);
}

void Physics::shutdown() {
    impl_->p2d.shutdown();
    if constexpr (physics3d_possible())
        if (auto* p3 = impl_->p3d.get()) p3->reset();
}

void Physics::reset() {
    nav_tile_cache_release();
    impl_->p2d.reset();
    if constexpr (physics3d_possible())
        if (auto* p3 = impl_->p3d.get()) p3->reset();
}

void Physics::sync(World& world) {
    impl_->p2d.sync(world);
    if constexpr (physics3d_possible())
        if (auto* p3 = impl_->p3d.get()) {
            p3->sync(world);
            p3->nav_update(world, true);
        }
}

void Physics::skip_step() {
    if constexpr (physics3d_possible())
        if (auto* p3 = impl_->p3d.get()) p3->skip_step();
}

void Physics::step(World& world, float dt) {
    if (dt <= 0.0f) return skip_step();
    impl_->p2d.step(world, dt);
    if constexpr (physics3d_possible())
        if (auto* p3 = impl_->p3d.get()) {
            p3->step(world, dt);
            p3->nav_update(world, true);
        }
}

void Physics::origin_shifted(World& world, Vec3 offset) {
    impl_->p2d.origin_shifted(world, offset);
    if constexpr (physics3d_possible())
        if (auto* p3 = impl_->p3d.get()) p3->origin_shifted(world, offset);
}

std::optional<RaycastHit> Physics::raycast2d(World& world, Vec2 from, Vec2 to, std::int32_t mask) {
    RaycastOptions o;
    o.mask = mask;
    return impl_->p2d.raycast(world, from, to, o);
}
std::optional<RaycastHit> Physics::raycast2d(World& world, Vec2 from, Vec2 to, const RaycastOptions& options) {
    return impl_->p2d.raycast(world, from, to, options);
}
std::vector<RaycastHit> Physics::raycast2d_all(World& world, Vec2 from, Vec2 to, const RaycastOptions& options) {
    return impl_->p2d.raycast_all(world, from, to, options);
}
std::vector<Entity> Physics::overlap_circle2d(World& world, Vec2 center, float radius, std::int32_t mask) {
    return impl_->p2d.overlap_circle(world, center, radius, mask);
}
std::vector<Entity> Physics::overlap_box2d(World& world, Rect box, std::int32_t mask) {
    return impl_->p2d.overlap_box(world, box, mask);
}
std::optional<RaycastHit> Physics::raycast3d(World& world, Vec3 origin, Vec3 dir, float maxDistance,
                                             std::int32_t mask) {
    RaycastOptions o;
    o.mask = mask;
    if constexpr (physics3d_possible())
        if (auto* p3 = impl_->p3d.get()) return p3->raycast(world, origin, dir, maxDistance, o);
    return std::nullopt;
}
std::optional<RaycastHit> Physics::raycast3d(World& world, Vec3 origin, Vec3 dir, float maxDistance,
                                             const RaycastOptions& options) {
    if constexpr (physics3d_possible())
        if (auto* p3 = impl_->p3d.get()) return p3->raycast(world, origin, dir, maxDistance, options);
    return std::nullopt;
}
std::vector<RaycastHit> Physics::raycast3d_all(World& world, Vec3 origin, Vec3 dir, float maxDistance,
                                               const RaycastOptions& options) {
    if constexpr (physics3d_possible())
        if (auto* p3 = impl_->p3d.get()) return p3->raycast_all(world, origin, dir, maxDistance, options);
    return {};
}
std::vector<Entity> Physics::overlap_sphere3d(World& world, Vec3 center, float radius, std::int32_t mask) {
    if constexpr (physics3d_possible())
        if (auto* p3 = impl_->p3d.get()) return p3->overlap_sphere(world, center, radius, mask);
    return {};
}
std::optional<RaycastHit> Physics::shape_cast2d(World& world, const CastShape& shape, Vec2 from, Vec2 to,
                                                const RaycastOptions& options) {
    return impl_->p2d.shape_cast(world, shape, from, to, options);
}
std::optional<RaycastHit> Physics::shape_cast3d(World& world, const CastShape& shape, Vec3 from, Vec3 to,
                                                const RaycastOptions& options) {
    if constexpr (physics3d_possible())
        if (auto* p3 = impl_->p3d.get()) return p3->shape_cast(world, shape, from, to, options);
    return std::nullopt;
}

std::optional<CharacterMoveResult> Physics::move_character(World& world, Entity e, Vec3 delta) {
    if constexpr (physics3d_possible())
        if (auto* p3 = impl_->p3d.get()) return p3->move_character(world, e, delta);
    return std::nullopt;
}
std::vector<std::string> Physics::problems3d() const {
    if constexpr (physics3d_possible())
        if (auto* p3 = impl_->p3d.get()) return p3->problems();
    return {};
}
std::vector<std::string> Physics::joint_problems3d() const {
    if constexpr (physics3d_possible())
        if (auto* p3 = impl_->p3d.get()) return p3->joint_problems();
    return {};
}
bool Physics::sleeping3d(Entity e) const {
    if constexpr (physics3d_possible())
        if (auto* p3 = impl_->p3d.get()) return p3->sleeping(e);
    return false;
}
bool Physics::sleeping(Entity e) const { return sleeping3d(e) || impl_->p2d.sleeping(e); }
void Physics::set_wheels(std::span<const WheelConstraint> wheels) {
    if constexpr (physics3d_possible())
        if (auto* p3 = impl_->p3d.get()) p3->set_wheels(wheels);
}
const std::vector<WheelState>& Physics::wheel_states() const {
    if constexpr (physics3d_possible())
        if (auto* p3 = impl_->p3d.get()) return p3->wheel_states();
    static const std::vector<WheelState> kNone;
    return kNone;
}
void Physics::put_to_sleep3d(World& world, const std::vector<Entity>& entities) {
    if constexpr (physics3d_possible())
        if (auto* p3 = impl_->p3d.get()) p3->put_to_sleep(world, entities);
}

std::vector<StartOverlap> Physics::start_overlaps3d(World& world) {
    if constexpr (physics3d_possible())
        if (auto* p3 = impl_->p3d.get()) {
            p3->sync(world);
            return p3->start_overlaps(world, false);
        }
    return {};
}

Result<std::vector<NavBakeStats>> Physics::nav_bake(World& world, const std::string& mesh) {
    if constexpr (physics3d_possible())
        if (auto* p3 = impl_->p3d.get()) {
            p3->sync(world);
            return p3->nav_bake(world, mesh);
        }
    return no_physics3d("nav.bake");
}
Result<NavPath> Physics::nav_find_path(World& world, Vec3 from, Vec3 to, const NavPathOptions& options) {
    if constexpr (physics3d_possible())
        if (auto* p3 = impl_->p3d.get()) return p3->nav_find_path(world, from, to, options);
    return no_physics3d("nav.findPath");
}
Result<std::vector<NavPath>> Physics::nav_find_paths(World& world, const std::vector<NavPathQuery>& queries) {
    if constexpr (physics3d_possible())
        if (auto* p3 = impl_->p3d.get()) return p3->nav_find_paths(world, queries);
    return no_physics3d("nav.findPaths");
}
std::vector<NavCell> Physics::nav_cells(World& world, std::size_t maxCells) {
    if constexpr (physics3d_possible())
        if (auto* p3 = impl_->p3d.get()) return p3->nav_cells(world, maxCells);
    return {};
}
std::vector<NavLinkDraw> Physics::nav_links(World& world) {
    if constexpr (physics3d_possible())
        if (auto* p3 = impl_->p3d.get()) return p3->nav_links(world);
    return {};
}
Json Physics::nav_info(World& world) {
    if constexpr (physics3d_possible())
        if (auto* p3 = impl_->p3d.get()) return p3->nav_info(world);
    return Json::object();
}

void Physics::apply_impulse(World& world, Entity e, Vec3 impulse) {
    if (impl_->p2d.has_body(e)) {
        impl_->p2d.apply_impulse(world, e, impulse);
        return;
    }
    if constexpr (physics3d_possible())
        if (auto* p3 = impl_->p3d.get(); p3 && p3->has_body(e)) p3->apply_impulse(world, e, impulse);
}
void Physics::apply_force(World& world, Entity e, Vec3 force) {
    if (impl_->p2d.has_body(e)) {
        impl_->p2d.apply_force(world, e, force);
        return;
    }
    if constexpr (physics3d_possible())
        if (auto* p3 = impl_->p3d.get(); p3 && p3->has_body(e)) p3->apply_force(world, e, force);
}
void Physics::apply_force_at_point(World& world, Entity e, Vec3 force, Vec3 worldPoint) {
    if (impl_->p2d.has_body(e)) {
        impl_->p2d.apply_force(world, e, force);  // 2D: the force goes through the centre (no torque)
        return;
    }
    if constexpr (physics3d_possible())
        if (auto* p3 = impl_->p3d.get(); p3 && p3->has_body(e)) p3->apply_force_at_point(world, e, force, worldPoint);
}
void Physics::apply_torque(World& world, Entity e, Vec3 torque) {
    if constexpr (physics3d_possible())
        if (auto* p3 = impl_->p3d.get(); p3 && p3->has_body(e)) p3->apply_torque(world, e, torque);
    (void)world;
    (void)e;
    (void)torque;
}
void Physics::set_velocity(World& world, Entity e, Vec3 velocity) {
    if (impl_->p2d.has_body(e)) {
        impl_->p2d.set_velocity(world, e, velocity);
        return;
    }
    if constexpr (physics3d_possible())
        if (auto* p3 = impl_->p3d.get(); p3 && p3->has_body(e)) p3->set_velocity(world, e, velocity);
}
bool Physics::is_grounded2d(World& world, Entity e, float tolerance) {
    return impl_->p2d.is_grounded(world, e, tolerance);
}

bool Physics::is_touching2d(World& world, Entity e, Vec2 direction, float tolerance) {
    return impl_->p2d.is_touching(world, e, direction, tolerance);
}
bool Physics::is_touching3d(World& world, Entity e, Vec3 direction, float tolerance) {
    if constexpr (physics3d_possible())
        if (auto* p3 = impl_->p3d.get()) return p3->is_touching(world, e, direction, tolerance);
    return false;
}
bool Physics::is_grounded(World& world, Entity e, float tolerance) {
    if (impl_->p2d.has_body(e)) return impl_->p2d.is_grounded(world, e, tolerance < 0.0f ? 2.0f : tolerance);
    if constexpr (physics3d_possible())
        if (auto* p3 = impl_->p3d.get(); p3 && p3->has_body(e))
            return p3->is_touching(world, e, {0, -1, 0}, tolerance < 0.0f ? 0.05f : tolerance);
    return false;
}

Json Physics::debug_state(const World& world) const {
    Json out = Json::array();
    impl_->p2d.debug_state(world, out);
    if constexpr (physics3d_possible())
        if (auto* p3 = impl_->p3d.get()) p3->debug_state(world, out);
    return out;
}

std::vector<Physics::DebugShape> Physics::debug_shapes(const World& world) const {
    std::vector<DebugShape> out;
    impl_->p2d.debug_shapes(world, out);
    if constexpr (physics3d_possible())
        if (auto* p3 = impl_->p3d.get()) p3->debug_shapes(world, out);
    return out;
}

std::optional<Physics::JointFrame3D> Physics::joint_frame3d(const World& world, Entity e) const {
    if constexpr (physics3d_possible())
        if (auto* p3 = impl_->p3d.get()) return p3->joint_frame(world, e);
    return std::nullopt;
}

}  // namespace fa
