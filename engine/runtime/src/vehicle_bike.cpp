// Motorbikes (docs/VEHICLES.md, "Motorbikes"): a vehicle whose wheels are all on its centre line is held up by a
// torque that leans it as its turn asks, atan(v^2 / (R g)). It runs after the wheeled system: it narrows the
// steering that system asked for, so the turn never wants more lean than Vehicle.maxLean. What outlives a step
// (Vehicle.leanTarget) is in the components.
#include <algorithm>
#include <cmath>
#include <utility>
#include <vector>

#include "fa/core/det_math.h"
#include "fa/physics/physics.h"
#include "fa/physics/wheels.h"
#include "fa/runtime/vehicle.h"
#include "fa/scene/components.h"
#include "fa/scene/vehicle.h"
#include "fa/scene/vehicle_math.h"

namespace fa {
namespace {

constexpr float kCentreLine = 0.1f;    // m: wheels this close to the middle are in line
constexpr float kLeastBase = 0.3f;     // m between the front and the rear wheel
constexpr float kStiffness = 49.0f;    // 1/s^2: the roll error closes like a spring of 7 rad/s...
constexpr float kDamping = 14.0f;      // 1/s: ...critically damped
constexpr float kRiderSpeed = 1.5f;    // m/s: below it a rider has a foot down...
constexpr float kRiderTilt = 20.0f;    // ...that holds this many degrees
constexpr float kTurningSpeed = 2.0f;  // m/s: below it the steering is not narrowed
constexpr float kGripUsed = 0.8f;      // share of the tyres' side grip a turn may ask for
constexpr float kLeanAhead = 15.0f;    // degrees: how far the steering may be ahead of the lean...
constexpr float kLeastAllowed = 8.0f;  // ...and what it always gives, so a turn can begin

float finite(float v) { return std::isfinite(v) ? v : 0.0f; }

// The bike as it stands: its frame in the world, degrees.
struct Pose {
    Vec3 up, forward, right;  // forward and right are level
    float lean = 0.0f;        // degrees, positive to the right
};

bool pose_of(const World& world, Entity e, Pose& out) {
    const Mat4 frame = world.world_matrix(e);
    out.up = normalize(frame.transform_dir({0, 1, 0}));
    const Vec3 nose = normalize(frame.transform_dir({0, 0, -1}));
    Vec3 level{nose.x, 0.0f, nose.z};
    if (!(length_sq(level) > 0.04f)) return false;  // standing on its nose or tail
    out.forward = normalize(level);
    out.right = cross(out.forward, {0, 1, 0});
    out.lean = degrees(det::atan2(dot(out.up, out.right), out.up.y));
    return std::isfinite(out.lean);
}

// Whether the wheels below `e` are all on its centre line, front and rear apart.
bool in_line(const World& world, Entity e) {
    const Mat4 into = world.world_matrix(e).inverse();
    const Transform* t = world.get<Transform>(e);
    const Vec3 scale = t ? t->scale : Vec3{1, 1, 1};
    int wheels = 0;
    float front = 0.0f, rear = 0.0f;
    std::vector<Entity> open{e};
    for (std::size_t i = 0; i < open.size(); ++i)
        for (const Entity child : world.children(open[i])) {
            if (world.get<Vehicle>(child)) continue;
            open.push_back(child);
            const Wheel* w = world.get<Wheel>(child);
            if (!w || !w->enabled) continue;
            const Vec3 at = into.transform_point(world.world_matrix(child).translation());
            if (std::fabs(at.x * scale.x) > kCentreLine) return false;
            const float z = at.z * scale.z;
            front = wheels ? std::min(front, z) : z;
            rear = wheels ? std::max(rear, z) : z;
            ++wheels;
        }
    return wheels >= 2 && rear - front >= kLeastBase;
}

class BikeFamily final : public VehicleFamily {
public:
    void before_step(const VehicleContext& context, std::vector<WheelConstraint>& wheels) override {
        steered_.clear();
        // The wheels of one vehicle come together.
        for (std::size_t first = 0, last = 0; first < wheels.size(); first = last) {
            const Entity chassis = wheels[first].chassis;
            float front = wheels[first].anchor.z, rear = front;
            bool line = true;
            for (last = first; last < wheels.size() && wheels[last].chassis == chassis; ++last) {
                line = line && std::fabs(wheels[last].anchor.x) <= kCentreLine;
                front = std::min(front, wheels[last].anchor.z);
                rear = std::max(rear, wheels[last].anchor.z);
            }
            if (line && last - first >= 2 && rear - front >= kLeastBase)
                balance(context, chassis, {wheels.data() + first, last - first}, front, rear);
        }
    }

    void after_step(const VehicleContext& context) override {
        for (const auto& [wheel, angle] : steered_)
            if (context.world.alive(wheel))
                if (Wheel* w = context.world.get<Wheel>(wheel)) w->steeringAngle = angle;
        steered_.clear();
    }

    void clear() override { steered_.clear(); }

    bool describe(const World& world, const Physics&, Entity e, Json& out) const override {
        const Vehicle* v = world.get<Vehicle>(e);
        Pose pose;
        if (!v || !(v->fallAngle > 0.0f) || !in_line(world, e) || !pose_of(world, e, pose)) return false;
        out["lean"] = std::round(pose.lean * 10.0f) / 10.0f;
        out["leanTarget"] = std::round(v->leanTarget * 10.0f) / 10.0f;
        out["fallen"] = std::fabs(pose.lean) > v->fallAngle;
        return true;
    }

private:
    void balance(const VehicleContext& context, Entity e, std::span<WheelConstraint> wheels, float front, float rear) {
        World& world = context.world;
        const World& read = world;
        const Vehicle& v = *read.get<Vehicle>(e);
        const RigidBody3D* body = read.get<RigidBody3D>(e);
        const float fallAngle = finite(v.fallAngle);
        Pose pose;
        if (!body || !(fallAngle > 0.0f) || !pose_of(read, e, pose)) return;

        const Collider3D* collider = read.get<Collider3D>(e);
        const Transform* transform = read.get<Transform>(e);
        const float com = ((collider ? collider->offset.y : 0.0f) + body->centerOfMass.y) *
                          std::fabs(transform ? transform->scale.y : 1.0f);
        float lowest = 0.0f;
        int grounded = 0, frontUp = 0, fronts = 0, rearUp = 0, rears = 0;
        for (std::size_t i = 0; i < wheels.size(); ++i) {
            const WheelConstraint& c = wheels[i];
            const Wheel& w = *read.get<Wheel>(c.wheel);
            const float bottom = c.anchor.y - c.restLength + w.compression - c.radius;
            lowest = i ? std::min(lowest, bottom) : bottom;
            grounded += w.grounded ? 1 : 0;
            if (c.anchor.z <= front + 0.1f) ++fronts, frontUp += w.grounded ? 0 : 1;
            if (c.anchor.z >= rear - 0.1f) ++rears, rearUp += w.grounded ? 0 : 1;
        }
        const float height = std::clamp(finite(com - lowest), 0.1f, 5.0f);
        const float mass = std::max(finite(body->mass), 0.001f);
        const Vec3 omega = body->angularVelocity * radians(1.0f);
        const float speed = finite(dot(body->velocity, pose.forward));
        const float pace = std::fabs(speed);

        // The lean the turn under way asks for, reached no faster than leanRate.
        const float maxLean = std::clamp(finite(v.maxLean), 0.0f, 70.0f);
        float wanted = pace > 1.0f ? degrees(det::atan2(-speed * finite(omega.y), kVehicleGravity)) : 0.0f;
        wanted = std::clamp(wanted, -maxLean, maxLean);
        const float step = std::max(finite(v.leanRate), 0.0f) * context.dt;
        const float target = std::clamp(wanted, finite(v.leanTarget) - step, finite(v.leanTarget) + step);
        world.get<Vehicle>(e)->leanTarget = target;

        narrow(read, v, wheels, rear - front, pace, pose.lean, maxLean);

        const float tilt = std::fabs(pose.lean);
        if (grounded == 0 || tilt > fallAngle) return;

        // A lifted end comes down.
        const bool wheelie = frontUp == fronts && rearUp == 0, stoppie = rearUp == rears && frontUp == 0;
        const float assist = std::clamp(finite(v.pitchAssist), 0.0f, 1.0f);
        if ((wheelie || stoppie) && assist > 0.0f) {
            const float half = 0.5f * (rear - front);
            const float inertia = mass * (height * height + half * half);
            const float rate = finite(dot(omega, pose.right));  // positive: the nose going up
            const float torque = wheelie ? -(6.0f + 8.0f * std::max(rate, 0.0f)) : 6.0f + 8.0f * std::max(-rate, 0.0f);
            context.physics.apply_torque(world, e, pose.right * (torque * assist * inertia));
        }

        // The roll.
        const float weight = mass * kVehicleGravity * height;
        float hold = 1.0f;
        if (v.stand == VehicleStand::Rider && pace < kRiderSpeed && tilt > kRiderTilt) return;
        if (v.stand == VehicleStand::None) {
            hold = std::clamp((pace - 0.5f) / 1.5f, 0.0f, 1.0f);
            // Perfectly upright it would stand for ever: it goes over to the left.
            if (pace < 0.5f && tilt < 1.0f) context.physics.apply_torque(world, e, pose.forward * (-0.15f * weight));
        }
        const float error = radians(target - pose.lean);
        const float rate = finite(dot(omega, pose.forward));
        if (std::fabs(error) < 0.004f && std::fabs(rate) < 0.02f) return;  // at rest it may sleep
        const float inertia = mass * (height * height + 0.04f);
        const float torque =
            std::clamp(inertia * (kStiffness * error - kDamping * rate), -1.2f * weight, 1.2f * weight) * hold;
        if (torque != 0.0f) context.physics.apply_torque(world, e, pose.forward * torque);
    }

    // At speed the handlebar turns less: the turn never needs more lean than maxLean nor more side grip than the
    // tyres have, and runs only a little ahead of the lean there is, as a rider leans first. Leaning, the wheel
    // turns about an axis that leans too, so the angle grows for the same line on the ground.
    void narrow(const World& world, const Vehicle& v, std::span<WheelConstraint> wheels, float base, float pace,
                float lean, float maxLean) {
        const float limit = steering_limit(v.maxSteerAngle, v.highSpeedSteerAngle, v.steerFadeSpeed, pace);
        // The handlebar angle whose turn leans the bike `degreesOfLean` at this speed.
        const auto angle_for = [&](float degreesOfLean) {
            const float bound = radians(degreesOfLean);
            const float tangent = det::sin(bound) / det::cos(bound);
            return degrees(det::atan2(base * kVehicleGravity * tangent, pace * pace));
        };
        float bound = maxLean;
        for (const WheelConstraint& c : wheels) {
            float peak = 0.0f;
            for (const Vec2& point : c.tyre.lateral) peak = std::max(peak, point.y);
            bound = std::min(bound, degrees(det::atan2(kGripUsed * peak * c.grip, 1.0f)));
        }
        const bool turning = pace > kTurningSpeed;
        const float scale = turning ? std::min(1.0f, angle_for(bound) / std::max(limit, 0.001f)) : 1.0f;
        const float leaned = std::max(det::cos(radians(lean)), 0.5f);
        for (WheelConstraint& c : wheels) {
            float angle = det::atan2(c.forward.x, -c.forward.z) * scale;
            if (std::fabs(angle) < 1e-6f) continue;
            if (turning) {
                const float toward = angle > 0.0f ? lean : -lean;
                const float allowed =
                    std::min(std::max(toward + kLeanAhead, kLeastAllowed), std::max(bound, kLeastAllowed));
                const float most = radians(angle_for(allowed));
                angle = std::clamp(angle, -most, most);
            }
            const float turned = det::atan2(det::sin(angle), det::cos(angle) * leaned);
            c.forward = {det::sin(turned), 0.0f, -det::cos(turned)};
            steered_.emplace_back(c.wheel, degrees(turned));
        }
    }

    std::vector<std::pair<Entity, float>> steered_;  // the step under way: the angles after_step writes
};

}  // namespace

std::unique_ptr<VehicleFamily> make_bike_vehicle_family() { return std::make_unique<BikeFamily>(); }

}  // namespace fa
