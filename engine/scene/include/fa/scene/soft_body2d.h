// SoftBody2D: a closed outline of points that behaves as jelly, slime, a balloon or a tyre (docs/SOFT_BODIES_2D.md).
//
// This header holds the component, its plain copyable runtime state (what a renderer reads to draw the body) and the pure
// math both of them need: the presets, the outline of a ready shape and the checks of a hand-written one. The simulation is
// in fa_physics (engine/physics/src/soft2d.cpp): it runs inside the 2D physics step, after the rigid bodies.
//
// Everything is deterministic: fa::det math for the outline, no wall clock and no random numbers.
#pragma once

#include <cstdint>
#include <span>
#include <string>
#include <vector>

#include "fa/core/math.h"
#include "fa/core/typed_array.h"
#include "fa/scene/components_world.h"  // WorldProblem

namespace fa {

class TypeRegistry;

enum class SoftBody2DPreset : std::int32_t { Jelly, Slime, Balloon, Tyre };
enum class SoftBody2DShape : std::int32_t { Circle, Box, Capsule, Polygon };

inline constexpr int kSoftBody2DMinPoints = 3;   // of a polygon outline
inline constexpr int kSoftBody2DMinCount = 8;    // of a ready shape (SoftBody2D.pointCount)
inline constexpr int kSoftBody2DMaxPoints = 64;  // of any outline

// The state of a simulated body. Plain data: copying it copies the body. Points, velocities and centres are in world space
// (world units), in outline order, counter-clockwise; `previous*` hold the values of one fixed step ago, so a renderer can
// blend both as it blends Transforms.
struct SoftBody2DRuntime {
    std::uint64_t owner = 0;      // Entity::bits() of the entity the state was built for (a copied state is built again)
    std::uint64_t signature = 0;  // of the shape fields: another value builds the outline again
    Vec2 scale{1.0f, 1.0f};       // the world scale the outline was built with

    std::vector<Vec2> points;
    std::vector<Vec2> previous;
    std::vector<Vec2> velocities;  // world units per second
    // Local space (centred on the outline's mean, scaled, not rotated): the authored outline and the same one with the dents
    // of plasticity. A point at rest is at center + rotate(angle) * plastic[i] * sqrt(inflation).
    std::vector<Vec2> rest;
    std::vector<Vec2> plastic;

    Vec2 center{};
    Vec2 previousCenter{};
    float angle = 0.0f;  // radians, counter-clockwise, not wrapped
    float previousAngle = 0.0f;

    // What the simulation last wrote to the Transform and to SoftBody2D.velocity: another value there is a teleport or a
    // velocity set by gameplay.
    Vec3 lastPos{};
    float lastRotZ = 0.0f;  // degrees
    Vec2 lastVelocity{};

    std::vector<float> dents;  // SoftBody2D.dents as last read or written: another value there is gameplay's

    float stillTime = 0.0f;  // seconds the body has been almost motionless
    std::int32_t tangledSteps = 0;
    bool asleep = false;

    bool built() const { return !points.empty(); }
};

struct SoftBody2D {
    bool enabled = true;
    SoftBody2DPreset preset = SoftBody2DPreset::Jelly;
    SoftBody2DShape shape = SoftBody2DShape::Circle;
    float radius = 32.0f;          // circle
    Vec2 size{64.0f, 64.0f};       // box, capsule
    std::int32_t pointCount = 24;  // circle, box, capsule
    ArrayF32 points;               // polygon: [x0, y0, x1, y1, ...]

    // Material: below 0 = the preset's value.
    float stiffness = -1.0f;
    float shapeStiffness = -1.0f;
    float pressure = -1.0f;
    float inflation = -1.0f;
    float damping = -1.0f;
    float plasticity = -1.0f;
    float friction = -1.0f;
    float bounciness = -1.0f;
    float dentLimit = 0.35f;

    float density = 1.0f;
    float gravityScale = 1.0f;
    float linearDamping = 0.0f;
    bool fixedRotation = false;
    bool allowSleep = true;
    std::int32_t layer = 0;
    std::int32_t mask = -1;
    Vec2 velocity{};  // of the centre, world units per second
    ArrayF32 dents;   // [dx0, dy0, ...] the plastic offsets of the points, written by the simulation

    SoftBody2DRuntime rt;  // not serialized
};

// The material a body is simulated with: the preset's values with the fields that are written (0 or more) on top, clamped
// to their ranges.
struct SoftBody2DMaterial {
    float stiffness = 0.0f;
    float shapeStiffness = 0.0f;
    float pressure = 0.0f;
    float inflation = 1.0f;
    float damping = 0.0f;
    float plasticity = 0.0f;
    float friction = 0.0f;
    float bounciness = 0.0f;
};

SoftBody2DMaterial soft_body2d_preset(SoftBody2DPreset preset);
SoftBody2DMaterial soft_body2d_material(const SoftBody2D& body);

// The outline in the entity's local space, before its scale: counter-clockwise and centred on its mean. Empty when a
// polygon cannot be used (soft_body2d_problems says why).
std::vector<Vec2> soft_body2d_outline(const SoftBody2D& body);

// The signed area of a closed outline (positive = counter-clockwise).
float soft_body2d_area(std::span<const Vec2> outline);
// Whether two edges of the closed outline that are not neighbours cross.
bool soft_body2d_self_intersects(std::span<const Vec2> outline);

// What is wrong with the fields of one component (contradictions reflection's ranges cannot see); pointers are inside the
// component, e.g. "/points".
std::vector<WorldProblem> soft_body2d_problems(const SoftBody2D& body);

void register_soft_body2d_components(TypeRegistry& registry);

}  // namespace fa
