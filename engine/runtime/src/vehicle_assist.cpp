// The driving aids that look at the whole vehicle (docs/VEHICLES.md, "Driving aids"): stability control, which brakes
// one wheel and cuts the engine through the constraints the wheeled system appended, and turning in the air. ABS and
// traction control are slip limits on those constraints (the solver holds them every sub-step), and the steering aid is
// part of the steering. It runs after the wheeled system; what outlives a step is in the components.
#include <algorithm>
#include <cmath>
#include <memory>
#include <span>
#include <vector>

#include "fa/core/det_math.h"
#include "fa/physics/physics.h"
#include "fa/physics/wheels.h"
#include "fa/runtime/vehicle.h"
#include "fa/scene/tracks.h"
#include "fa/scene/components.h"
#include "fa/scene/vehicle.h"
#include "fa/scene/vehicle_math.h"

namespace fa {
namespace {

constexpr float kStabilitySpeed = 5.0f;  // m/s forwards below which stability control stays out
constexpr float kYawSlack = 0.08f;       // rad/s the yaw may be off before it acts, plus a tenth of the yaw asked for
constexpr float kSlideAngle = 8.0f;      // degrees of the body's sideslip that count as sliding
constexpr float kAirRate = 2.5f;         // rad/s of pitch and yaw asked for in the air at full input

float unit(float v) { return std::isfinite(v) ? std::clamp(v, 0.0f, 1.0f) : 0.0f; }

// The vehicle's axes in the world and what its constraints say about its shape.
struct Frame {
    Vec3 forward, up, right;
    float front = 0.0f, rear = 0.0f, leftmost = 0.0f, rightmost = 0.0f;  // the extent of its wheels in its own axes
};

Frame frame_of(const World& world, Entity e, std::span<const WheelConstraint> wheels) {
    const Mat4 m = world.world_matrix(e);
    Frame f;
    f.forward = normalize(m.transform_dir({0, 0, -1}));
    f.up = normalize(m.transform_dir({0, 1, 0}));
    f.right = normalize(m.transform_dir({1, 0, 0}));
    f.front = f.rear = wheels.front().anchor.z;
    f.leftmost = f.rightmost = wheels.front().anchor.x;
    for (const WheelConstraint& c : wheels) {
        f.front = std::min(f.front, c.anchor.z);
        f.rear = std::max(f.rear, c.anchor.z);
        f.leftmost = std::min(f.leftmost, c.anchor.x);
        f.rightmost = std::max(f.rightmost, c.anchor.x);
    }
    return f;
}

// The distance its steering angle works over: from the line it turns about to the steered wheels, which is half the
// distance between the axles when they all steer. 0 when none steers.
float steering_base(const World& world, const Vehicle& v, std::span<const WheelConstraint> wheels) {
    std::vector<WheelPlacement> places;
    places.reserve(wheels.size());
    for (const WheelConstraint& c : wheels) {
        const Wheel* w = world.get<Wheel>(c.wheel);
        if (w) places.push_back({c.anchor.x, c.anchor.z, w->axle, w->steered, w->driven, w->handbrake});
    }
    return steering_geometry(places, wheel_layout(places, v.drive)).wheelbase;
}

// Brakes one wheel and takes engine torque away when the vehicle turns more or less than its steering asks. True when
// it acted.
bool stabilise(const World& world, const Vehicle& v, const RigidBody3D& body, const Frame& f,
               std::span<WheelConstraint> wheels) {
    // Not on what has no engine (a trailer follows what pulls it), a bike, or a driver sliding on the handbrake.
    // (A tracked vehicle is kept off where this is called: it steers by the speeds of its sides.)
    if (!(v.stability > 0.0f) || v.torqueCurve.empty() || v.handbrake > 0.0f) return false;
    const float speed = dot(body.velocity, f.forward);
    if (!(speed >= kStabilitySpeed) || f.up.y < 0.5f || f.rear - f.front < 0.3f || f.rightmost - f.leftmost < 0.2f)
        return false;
    const float wheelbase = steering_base(world, v, wheels);
    if (wheelbase < 0.1f) return false;
    int grounded = 0;
    float mu = 0.0f;
    for (const WheelConstraint& c : wheels) {
        const Wheel* w = world.get<Wheel>(c.wheel);
        if (!w || !w->grounded) continue;
        ++grounded;
        mu += tyre_curve_at(c.tyre.lateral, tyre_curve_peak(c.tyre.lateral)) * c.grip;
    }
    if (grounded < 2) return false;
    mu /= static_cast<float>(grounded);

    // Yaw rates about the vehicle's up axis: positive turns left, the steering angle positive turns right.
    const float yaw = dot(body.angularVelocity, f.up) * radians(1.0f);
    const float held = mu * kVehicleGravity / speed;  // the fastest turn the tyres hold at this speed
    const float wanted = std::clamp(-speed * det::tan(radians(v.steeringAngle)) / wheelbase, -held, held);
    const float error = yaw - wanted, slack = kYawSlack + 0.1f * std::fabs(wanted);
    const float slide = degrees(det::atan2(dot(body.velocity, f.right), speed));
    const bool more = yaw * wanted < 0.0f || std::fabs(yaw) > std::fabs(wanted);
    float over = more ? std::fabs(error) - slack : 0.0f;
    // A slide that the yaw is still feeding counts too, whatever the steering says.
    const float slid = slide * yaw > 0.0f ? (std::fabs(slide) - kSlideAngle) / 30.0f : 0.0f;
    over = std::max(over, slid);
    const float under = more ? 0.0f : std::fabs(error) - 3.0f * slack;
    const float strength = unit(v.stability);
    const bool spinning = over > 0.0f;
    const float amount = strength * (spinning ? unit(over / 0.35f) : 0.5f * unit(under / 0.6f));
    if (!(amount > 0.01f)) return false;

    // Turning too much: the outer front wheel. Too little: the inner rear one. Both lie on the side of the error.
    const float side = over == slid && spinning ? (yaw > 0.0f ? 1.0f : -1.0f) : (error > 0.0f ? 1.0f : -1.0f);
    WheelConstraint* chosen = nullptr;
    for (WheelConstraint& c : wheels) {
        if (!(c.anchor.x * side > 0.05f)) continue;
        if (!chosen || (spinning ? c.anchor.z < chosen->anchor.z : c.anchor.z > chosen->anchor.z)) chosen = &c;
    }
    for (WheelConstraint& c : wheels) c.driveTorque *= 1.0f - amount;
    if (chosen) {
        const float peak = tyre_curve_peak(chosen->tyre.longitudinal);
        chosen->brakeTorque += amount * tyre_curve_at(chosen->tyre.longitudinal, peak) * chosen->grip *
                               chosen->nominalLoad * chosen->radius;
        if (!(chosen->antiLockSlip > 0.0f)) chosen->antiLockSlip = assist_slip_limit(peak, 1.0f);
    }
    return true;
}

// With no wheel on the ground the throttle pitches the nose down, the brake lifts it and the steering turns it.
void steer_in_the_air(const VehicleContext& context, Entity e, const Vehicle& v, const RigidBody3D& body,
                      const Frame& f) {
    if (!(v.airControl > 0.0f) || !(v.airTime > 0.1f)) return;
    const float pitch = unit(v.brake) - unit(v.throttle);
    const float turn = std::isfinite(v.steerInput) ? std::clamp(v.steerInput, -1.0f, 1.0f) : 0.0f;
    if (pitch == 0.0f && turn == 0.0f) return;
    const float mass = std::isfinite(body.mass) ? std::max(body.mass, 0.001f) : 1.0f;
    const float length2 = (f.rear - f.front) * (f.rear - f.front),
                width2 = (f.rightmost - f.leftmost) * (f.rightmost - f.leftmost);
    // The inertia is that of a body a little longer than its wheels, so the same rate suits a toy and a lorry.
    const Vec3 omega = body.angularVelocity * radians(1.0f);
    Vec3 torque{};
    if (pitch != 0.0f)
        torque = f.right * (mass * 1.3f * length2 / 8.0f * 5.0f * (pitch * kAirRate - dot(omega, f.right)));
    if (turn != 0.0f)
        torque =
            torque + f.up * (mass * 1.3f * (length2 + width2) / 8.0f * 5.0f * (-turn * kAirRate - dot(omega, f.up)));
    context.physics.apply_torque(context.world, e, torque * unit(v.airControl));
}

class AssistFamily final : public VehicleFamily {
public:
    void before_step(const VehicleContext& context, std::vector<WheelConstraint>& wheels) override {
        World& world = context.world;
        const World& read = world;
        // The wheels of one vehicle come together.
        for (std::size_t first = 0, last = 0; first < wheels.size(); first = last) {
            const Entity e = wheels[first].chassis;
            for (last = first + 1; last < wheels.size() && wheels[last].chassis == e; ++last) {
            }
            const Vehicle* v = read.get<Vehicle>(e);
            const RigidBody3D* body = read.get<RigidBody3D>(e);
            if (!v || !body) continue;
            const std::span<WheelConstraint> own{wheels.data() + first, last - first};
            bool acted = false;
            if (v->stability > 0.0f || v->airControl > 0.0f) {
                const Frame f = frame_of(read, e, own);
                acted = !read.get<Tracks>(e) && stabilise(read, *v, *body, f, own);
                steer_in_the_air(context, e, *v, *body, f);
            }
            if (acted != v->stabilityActive) world.get<Vehicle>(e)->stabilityActive = acted;
        }
    }

    // ABS and traction control's flags are written by the wheeled family, from the wheels.
    void after_step(const VehicleContext&) override {}

    bool describe(const World& world, const Physics&, Entity e, Json& out) const override {
        const Vehicle* v = world.get<Vehicle>(e);
        if (!v || !(v->abs > 0.0f || v->tractionControl > 0.0f || v->stability > 0.0f || v->steerAssist > 0.0f))
            return false;
        out["aidsActing"] = Json::object({{"abs", v->absActive},
                                          {"tractionControl", v->tractionActive},
                                          {"stability", v->stabilityActive},
                                          {"steerAssist", v->steerAssistActive}});
        return true;
    }
};

}  // namespace

std::unique_ptr<VehicleFamily> make_assist_vehicle_family() { return std::make_unique<AssistFamily>(); }

}  // namespace fa
