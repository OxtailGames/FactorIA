// The buoyancy system (M109, docs/WATER_PHYSICS.md): floats every enabled entity that has a Buoyancy and a dynamic RigidBody3D on the Water
// components (fa/scene/water.h). The engine calls update() once per fixed step, right before physics.step(), so the forces it applies are
// the ones the step integrates and the waves it reads are the ones of the engine clock. It is a pure function of the World (components, the
// clock, the bodies' state) and of the order of the entities (sorted by id, never by hash or address): a replay floats the same bit for bit.
//
// What it does for each body (the details and the numbers are in docs/WATER_PHYSICS.md):
//   * the float points: Buoyancy.points (local offsets), or the points derived from the Collider3D (box and capsule: the four bottom corners of
//     the bounding box; sphere: its bottom pole; convex and mesh: the four bottom corners of the model's bounding box);
//   * for each point the water under it (water_sample_at through the one WaterCache of this system, whose `meshBounds` reads models so a Water
//     of shape mesh covers its real footprint), its depth below the surface and the submerged fraction depth / draft (clamped to 0..1);
//   * an upward force at that point, waterDensity * g * (volume / points) * fraction * buoyancyScale, with g the scene's gravity: the body
//     rights itself and rolls with the waves (Physics::apply_force_at_point); the lift of a body never exceeds kBuoyancyMaxLift times its
//     weight;
//   * drag against the water's velocity (the current times flowForce) and the body's spin, only while a point is submerged, scaled by the
//     submerged share of the points and kept stable at any step length (the factor never passes kBuoyancyMaxDragStep of the
//     step). With Buoyancy.hullDrag other than [1, 1, 1] each axis of the body has its own factor (a keel), and the one
//     along the body's up axis acts at the wet points, so it damps pitching and rolling too;
//   * planing (Buoyancy.planingLift): going ahead, a lift at the bow that grows with the speed squared.
#pragma once

#include <cstdint>
#include <map>
#include <string>
#include <utility>

#include "fa/core/math.h"
#include "fa/physics/physics.h"
#include "fa/scene/water.h"
#include "fa/scene/world.h"

namespace fa {

// The most a body's total lift can be, as a multiple of its weight (mass * g): a tiny body in a dense sea cannot explode the solver.
inline constexpr float kBuoyancyMaxLift = 50.0f;

// Planing (Buoyancy.planingLift): the most it lifts, as a multiple of the weight; the submerged share of the points under
// which the lift fades with it; how far ahead of the centre it pushes, as a share of the body's length; and the bow-up
// trim (the sine of the angle) at which it stops pushing ahead of the centre, so that it never loops the hull over.
inline constexpr float kPlaningMaxShare = 0.25f;
inline constexpr float kPlaningFullWet = 0.1f;
inline constexpr float kPlaningArm = 0.3f;
inline constexpr float kPlaningTrim = 0.1f;
inline constexpr float kPlaningMinSpeed = 1.0f;  // m/s under which there is none
// The drag of a step removes at most this share of the relative velocity (so a drag of 100 per second at 60 Hz is stable).
inline constexpr float kBuoyancyMaxDragStep = 0.9f;

class BuoyancySystem {
public:
    BuoyancySystem();
    BuoyancySystem(const BuoyancySystem&) = delete;
    BuoyancySystem& operator=(const BuoyancySystem&) = delete;

    // Applies this step's forces to the bodies. `dt` is the fixed step in seconds (what physics.step is given). Nothing happens for a
    // non-positive or non-finite dt, and no World without a Buoyancy costs more than one walk of the (empty) component list.
    void update(World& world, Physics& physics, double dt);

    // The cache water_sample_at should use with `world` (its `meshBounds` reads the models of this project and the meshes of `world`).
    // water.sample asks for it, so it reports the same area the bodies float on.
    WaterCache& cache(const World& world);

    // Forgets what it cached (the bounds of the models read, the water sets): a scene load.
    void clear();

    // For the tests: bodies that got a force in the last update().
    std::size_t floating() const { return floating_; }

private:
    bool bounds_of(const std::string& path, Vec3& lo, Vec3& hi);

    const World* world_ = nullptr;
    WaterCache cache_;
    // A model's local bounds, read once. A failed read is kept only to warn once and to look again when the file changes.
    struct Bounds {
        bool found = false;
        bool warned = false;
        Vec3 lo{}, hi{};
        std::int64_t mtime = 0;     // fs::modified_time when it was read
        std::uint64_t checked = 0;  // the update() tick of the last look at a failed file
    };
    static constexpr std::uint64_t kRetryTicks = 60;  // a failed file is looked at again every this many updates
    std::map<std::string, Bounds> bounds_;
    std::uint64_t tick_ = 0;
    std::size_t floating_ = 0;
};

}  // namespace fa
