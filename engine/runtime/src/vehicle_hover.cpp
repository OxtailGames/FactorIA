// Hovercraft (docs/VEHICLES.md, "Hovercraft"): each HoverCushion holds its body over the ground or the water under it,
// by forces at twelve points of its bottom, before the physics step. Propeller children of medium "air" push and steer
// it (vehicle_boat.cpp, which also reads the driver of a vehicle of kind "hovercraft"). The inflation is kept in the
// component, so a step is a function of the saved world. The pure formulas are in fa/scene/hover.h.
#include <algorithm>
#include <array>
#include <cmath>
#include <limits>
#include <optional>
#include <vector>

#include "fa/core/det_math.h"
#include "fa/physics/physics.h"
#include "fa/runtime/vehicle.h"
#include "fa/scene/components.h"
#include "fa/scene/hover.h"
#include "fa/scene/mesh_store.h"
#include "fa/scene/vehicle.h"
#include "fa/scene/vehicle_math.h"
#include "fa/scene/water.h"

namespace fa {
namespace {

constexpr int kAcross = 3, kAlong = 4, kPoints = kAcross * kAlong;
constexpr float kSpread = 0.45f;  // of the size, how far from the middle the outer points are
constexpr float kMaxStep = 0.2f;  // the most of a speed one step of a damper takes

float finite_or_zero(float v) { return std::isfinite(v) ? v : 0.0f; }
Vec3 finite_or_zero(Vec3 v) { return {finite_or_zero(v.x), finite_or_zero(v.y), finite_or_zero(v.z)}; }
float within(float v, float low, float high) { return clamp(finite_or_zero(v), low, high); }

// The cushion of `e` in the step: false when its body cannot be pushed.
bool hover_step(const VehicleContext& context, Entity e, HoverCushion& cushion) {
    const World& world = context.world;
    const RigidBody3D* body = world.get<RigidBody3D>(e);
    if (!body || body->type != BodyType::Dynamic || !(body->mass > 0.0f) || !std::isfinite(body->mass)) return false;
    const float dt = context.dt;
    const float step = dt / std::max(within(cushion.spinUp, 0.0f, 60.0f), dt);
    const float lift = within(cushion.lift, 0.0f, 1.0f);
    const float inflation = within(cushion.inflation, 0.0f, 1.0f);
    cushion.inflation = inflation + clamp(lift - inflation, -step, step);
    const float gravity = -world.settings().gravity3D.y;
    if (!(cushion.inflation > 0.0f) || !(gravity > 0.0f) || !std::isfinite(gravity)) {
        cushion.gap = 0.0f;
        cushion.overWater = false;
        return true;
    }

    const Mat4 frame = world.world_matrix(e);
    const Vec3 origin = frame.transform_point({});
    const Vec3 x = frame.transform_point({1, 0, 0}) - origin;
    const Vec3 y = frame.transform_point({0, 1, 0}) - origin;
    const Vec3 z = frame.transform_point({0, 0, 1}) - origin;
    const Vec3 scale{length(x), length(y), length(z)};
    if (!(scale.x > 1e-6f && scale.y > 1e-6f && scale.z > 1e-6f)) return true;
    const Vec3 right = x * (1.0f / scale.x), up = y * (1.0f / scale.y), back = z * (1.0f / scale.z);

    // The bottom of the collider and its footprint, in metres along the entity's axes, and how thick the hull is.
    Vec3 bottom{};
    Vec2 size{2.0f, 3.0f};
    float thickness = std::numeric_limits<float>::max();  // without a collider nothing can rest on it
    Vec3 massAt = body->centerOfMass;
    if (const Collider3D* c = world.get<Collider3D>(e)) {
        massAt += c->offset;
        Vec3 centre = c->offset, half{};
        bool known = true;
        switch (c->shape) {
            case ColliderShape3D::Box: half = c->size * 0.5f; break;
            case ColliderShape3D::Sphere: half = {c->radius, c->radius, c->radius}; break;
            case ColliderShape3D::Capsule: half = {c->radius, std::max(0.5f * c->height, c->radius), c->radius}; break;
            case ColliderShape3D::Convex:
            case ColliderShape3D::Mesh: {
                // The model the physics shapes the hull with.
                const auto mesh = mesh_geometry_for(context.world.meshes(), c->mesh, nullptr, world.import_limits());
                known = mesh != nullptr;
                if (mesh) {
                    centre += (mesh->bmin + mesh->bmax) * 0.5f;
                    half = (mesh->bmax - mesh->bmin) * 0.5f;
                }
                break;
            }
            case ColliderShape3D::Heightfield: known = false; break;
        }
        if (known) {
            bottom = {centre.x * scale.x, (centre.y - half.y) * scale.y, centre.z * scale.z};
            size = {2.0f * half.x * scale.x, 2.0f * half.z * scale.z};
            thickness = 2.0f * half.y * scale.y;
        }
    }
    if (cushion.size.x > 0.0f) size.x = cushion.size.x;
    if (cushion.size.y > 0.0f) size.y = cushion.size.y;
    size = {within(size.x, 0.1f, 1000.0f), within(size.y, 0.1f, 1000.0f)};
    const Vec3 middle = bottom + finite_or_zero(cushion.offset);
    const float height = within(cushion.height, 0.02f, 100.0f);

    std::array<Vec3, kPoints> at;
    for (int i = 0; i < kPoints; ++i) {
        const float across = (static_cast<float>(i % kAcross) / (kAcross - 1) * 2.0f - 1.0f) * kSpread * size.x;
        const float along = (static_cast<float>(i / kAcross) / (kAlong - 1) * 2.0f - 1.0f) * kSpread * size.y;
        at[static_cast<std::size_t>(i)] =
            origin + right * (middle.x + across) + up * middle.y + back * (middle.z + along);
    }
    std::array<std::optional<WaterSample>, kPoints> water;
    water_sample_many(world, at, water, &context.water);

    // What is under each point: the ground (a ray from a skirt above it) or the water, whichever is higher. The ray never
    // starts above the middle of the hull: what rests on the deck is not ground.
    const float above = std::min(height, 0.5f * finite_or_zero(thickness));
    std::array<float, kPoints> gap{};
    std::array<bool, kPoints> sealed{};
    Vec3 normal{};
    int open = 0, wet = 0, held = 0;
    float sum = 0.0f;
    RaycastOptions options;
    options.ignore = e;
    for (std::size_t i = 0; i < at.size(); ++i) {
        const Vec3 from = at[i] + Vec3{0.0f, above, 0.0f};
        const auto hit = context.physics.raycast3d(context.world, from, {0.0f, -1.0f, 0.0f}, 3.0f * height, options);
        bool found = hit.has_value();
        float surface = found ? hit->point.y : 0.0f;
        Vec3 n = found ? hit->normal : Vec3{};
        if (water[i] && (!found || water[i]->height >= surface) && std::isfinite(water[i]->height)) {
            found = true;
            surface = water[i]->height;
            n = {0.0f, 1.0f, 0.0f};
            ++wet;
        }
        gap[i] = found ? std::max(at[i].y - surface, 0.0f) : 2.0f * height;
        sealed[i] = found && gap[i] < 2.0f * height;
        if (!sealed[i]) {
            ++open;
            continue;
        }
        normal += n;
        sum += gap[i];
        ++held;
    }
    cushion.gap = held ? sum / static_cast<float>(held) : 2.0f * height;
    cushion.overWater = wet * 2 > kPoints;
    if (held == 0 || !(up.y > 0.3f)) return true;

    const float mass = body->mass;
    const float share = mass / static_cast<float>(kPoints);
    const float slope = det::atan2(std::sqrt(normal.x * normal.x + normal.z * normal.z), normal.y) / kDegToRad;
    const float seal = hover_seal_share(static_cast<float>(open) / static_cast<float>(kPoints)) *
                       hover_slope_share(slope, within(cushion.maxSlope, 0.0f, 80.0f)) * cushion.inflation;
    const float damper =
        std::min(2.0f * within(cushion.damping, 0.0f, 10.0f) * std::sqrt(gravity / height), kMaxStep / dt) * share *
        cushion.inflation;
    const Vec3 com = frame.transform_point(massAt);
    const Vec3 velocity = finite_or_zero(body->velocity);
    const Vec3 spin = finite_or_zero(body->angularVelocity) * kDegToRad;
    for (std::size_t i = 0; i < at.size(); ++i) {
        if (!sealed[i]) continue;
        const float closing = dot(velocity + cross(spin, at[i] - com), up);
        // A cushion only pushes: the damper never pulls the hull down.
        const float push = std::max(share * gravity * seal * hover_support(gap[i], height) - damper * closing, 0.0f);
        context.physics.apply_force_at_point(context.world, e, up * push, at[i]);
    }

    // The cushion's own friction: against sliding sideways and against yawing.
    const Vec3 side = right - Vec3{0.0f, right.y, 0.0f};
    const float slide = dot(velocity, side);
    const float sideDrag = std::min(within(cushion.sideDrag, 0.0f, 100.0f), kMaxStep / dt) * cushion.inflation;
    context.physics.apply_force(context.world, e, side * (-sideDrag * mass * slide));
    const float yawDrag = std::min(within(cushion.yawDamping, 0.0f, 100.0f), kMaxStep / dt) * cushion.inflation;
    const float inertia = mass * (size.x * size.x + size.y * size.y) / 12.0f;
    context.physics.apply_torque(context.world, e, up * (-yawDrag * inertia * dot(spin, up)));
    if (const Vehicle* v = world.get<Vehicle>(e)) {
        const float pace = length(velocity);
        const float drag = pace > 0.5f ? aero_drag(v->dragArea, pace) : 0.0f;
        if (drag > 0.0f)
            context.physics.apply_force(context.world, e, velocity * (-std::min(drag / pace, kMaxStep * mass / dt)));
    }
    return true;
}

class HoverFamily final : public VehicleFamily {
public:
    void before_step(const VehicleContext& context, std::vector<WheelConstraint>&) override {
        World& world = context.world;
        if (!(context.dt > 0.0f) || !std::isfinite(context.dt)) return;
        std::vector<Entity> craft;
        world.each<HoverCushion>([&](Entity e, HoverCushion&) { craft.push_back(e); });
        std::sort(craft.begin(), craft.end(), [](Entity a, Entity b) { return a.bits() < b.bits(); });
        for (const Entity e : craft)
            if (!world.pending_destroy(e) && world.active_in_hierarchy(e))
                (void)hover_step(context, e, *world.get<HoverCushion>(e));
    }

    void after_step(const VehicleContext&) override {}

    bool describe(const World& world, const Physics&, Entity e, Json& out) const override {
        const HoverCushion* c = world.get<HoverCushion>(e);
        if (!c) return false;
        const auto round3 = [](float x) { return std::round(static_cast<double>(x) * 1000.0) / 1000.0; };
        out["cushion"] = {{"inflation", round3(c->inflation)}, {"gap", round3(c->gap)}, {"overWater", c->overWater}};
        return true;
    }
};

}  // namespace

std::unique_ptr<VehicleFamily> make_hover_vehicle_family() { return std::make_unique<HoverFamily>(); }

}  // namespace fa
