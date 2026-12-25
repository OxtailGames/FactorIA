#include "fa/scene/vehicle_math.h"

#include <algorithm>
#include <cmath>
#include <iterator>
#include <numeric>

#include "fa/core/det_math.h"

namespace fa {
namespace {

float finite(float v) { return std::isfinite(v) ? v : 0.0f; }
float positive(float v) { return finite(v) > 0.0f ? v : 0.0f; }
float unit(float v) { return std::min(positive(v), 1.0f); }  // 0..1

struct TyrePreset {
    const char* name;
    Vec2 longPeak, longSlide, latPeak, latSlide;
    float loadSensitivity, looseGrip;
};
const TyrePreset kTyres[] = {
    {"road", {0.10f, 1.05f}, {1.0f, 0.80f}, {8.0f, 1.0f}, {30.0f, 0.80f}, 0.10f, 1.0f},
    {"sport", {0.09f, 1.30f}, {0.8f, 1.05f}, {7.0f, 1.30f}, {25.0f, 1.05f}, 0.10f, 0.85f},
    {"race", {0.08f, 1.70f}, {0.6f, 1.30f}, {6.0f, 1.70f}, {20.0f, 1.35f}, 0.12f, 0.65f},
    {"offroad", {0.15f, 0.95f}, {1.0f, 0.85f}, {11.0f, 0.90f}, {40.0f, 0.80f}, 0.08f, 1.35f},
    {"truck", {0.12f, 0.85f}, {1.0f, 0.65f}, {9.0f, 0.80f}, {30.0f, 0.65f}, 0.15f, 1.10f},
    {"kart", {0.08f, 1.50f}, {0.8f, 1.20f}, {6.0f, 1.50f}, {25.0f, 1.20f}, 0.08f, 0.75f},
    {"drift", {0.12f, 1.10f}, {1.0f, 1.00f}, {12.0f, 1.00f}, {45.0f, 0.95f}, 0.05f, 0.90f},
    {"motorbike", {0.10f, 1.20f}, {0.8f, 0.90f}, {7.0f, 1.20f}, {25.0f, 0.90f}, 0.10f, 0.90f},
};

}  // namespace

float rpm_to_omega(float rpm) { return rpm * (kTau / 60.0f); }
float omega_to_rpm(float omega) { return omega * (60.0f / kTau); }

// ---- engine and clutch ----------------------------------------------------------------------------------------------------

float vehicle_curve_at(std::span<const Vec2> points, float x) {
    if (points.empty()) return 0.0f;
    const float at = finite(x);
    if (at <= points.front().x) return points.front().y;
    for (std::size_t i = 1; i < points.size(); ++i) {
        if (at > points[i].x) continue;
        const Vec2 a = points[i - 1], b = points[i];
        const float span = b.x - a.x;
        return span > 0.0f ? a.y + (b.y - a.y) * ((at - a.x) / span) : b.y;
    }
    return points.back().y;
}

float engine_torque(std::span<const Vec2> curve, float rpm, float throttle, float maxRpm, float braking) {
    const float speed = finite(rpm), limit = positive(maxRpm);
    const float pedal = speed >= limit && limit > 0.0f ? 0.0f : unit(throttle);
    const float drag = limit > 0.0f ? positive(braking) * std::clamp(speed / limit, 0.0f, 2.0f) : 0.0f;
    return vehicle_curve_at(curve, speed) * pedal - drag * (1.0f - pedal);
}

float idle_throttle(float rpm, float idleRpm, float throttle) {
    const float idle = positive(idleRpm), pedal = unit(throttle);
    if (idle <= 0.0f || finite(rpm) >= idle) return pedal;
    return std::max(pedal, unit((idle - finite(rpm)) / (0.25f * idle)));
}

float clutch_engagement(float engineRpm, float gearboxRpm, float idleRpm, float pedal, bool shifting) {
    if (shifting) return 0.0f;
    const float idle = positive(idleRpm);
    float taken = 1.0f;
    if (idle > 0.0f) {
        const float fastest = std::max(finite(engineRpm), std::fabs(finite(gearboxRpm)));
        taken = unit((fastest - idle) / (0.6f * idle));
    }
    return taken * (1.0f - unit(pedal));
}

float clutch_torque(float engineOmega, float gearboxOmega, float engineInertia, float gearboxInertia, float capacity,
                    float engagement, float dt) {
    const float a = positive(engineInertia), b = positive(gearboxInertia), step = positive(dt);
    if (a <= 0.0f || b <= 0.0f || step <= 0.0f) return 0.0f;
    const float sync = (finite(engineOmega) - finite(gearboxOmega)) * (a * b / (a + b)) / step;
    const float limit = positive(capacity) * unit(engagement);
    return std::clamp(finite(sync), -limit, limit);
}

// ---- gearbox --------------------------------------------------------------------------------------------------------------

namespace {
int top_gear(const GearboxSettings& box) {
    return static_cast<int>(std::min<std::size_t>(box.gears.size(), static_cast<std::size_t>(kVehicleMaxGears)));
}
}  // namespace

float gear_ratio(const GearboxSettings& box, int gear) {
    const float last = positive(box.finalDrive);
    if (gear == -1) return -positive(box.reverseRatio) * last;
    if (gear < 1 || gear > top_gear(box)) return 0.0f;
    return positive(box.gears[static_cast<std::size_t>(gear - 1)]) * last;
}

GearState shift_step(const GearboxSettings& box, GearState state, const ShiftInput& in, float dt) {
    const int top = top_gear(box);
    GearState s = state;
    s.gear = std::clamp(s.gear, -1, top);
    s.target = std::clamp(s.target, -1, top);
    if (finite(s.timer) > 0.0f) {
        s.timer -= positive(dt);
        // A tenth of a millisecond of slack: a shiftTime of a whole number of steps ends on that step.
        if (s.timer <= 1e-4f) {
            s.gear = s.target;
            s.timer = 0.0f;
        }
        return s;
    }
    s.timer = 0.0f;
    s.target = s.gear;
    const auto go = [&](int to) {
        to = std::clamp(to, -1, top);
        if (to == s.gear) return;
        s.target = to;
        if (s.gear == 0 || positive(box.shiftTime) <= 0.0f)
            s.gear = to;
        else
            s.timer = box.shiftTime;
    };
    if (box.transmission == Transmission::Manual || in.request <= 0) {
        go(std::max(in.request, -1));
        return s;
    }
    const float throttle = unit(in.throttle), brake = unit(in.brake);
    const bool stopped = std::max(std::fabs(finite(in.speed)), finite(in.pace)) < 0.5f;
    if (box.autoReverse && stopped && brake > 0.1f && throttle < 0.1f) {
        go(-1);
    } else if (s.gear < 0) {
        if (!box.autoReverse || (stopped && throttle > 0.1f && brake < 0.1f)) go(1);
    } else if (s.gear == 0) {
        go(1);
    } else {
        const float wheel = positive(in.wheelRpm);
        const float rpm = wheel * gear_ratio(box, s.gear);
        if (s.gear < top && rpm > box.shiftUpRpm && wheel * gear_ratio(box, s.gear + 1) > box.shiftDownRpm)
            go(s.gear + 1);
        else if (s.gear > 1 && rpm < box.shiftDownRpm && wheel * gear_ratio(box, s.gear - 1) < box.shiftUpRpm)
            go(s.gear - 1);
    }
    return s;
}

Pedals gear_pedals(const GearboxSettings& box, int gear, int request, float throttle, float brake) {
    const Pedals held{unit(throttle), unit(brake)};
    if (box.transmission == Transmission::Automatic && box.autoReverse && gear < 0 && request > 0)
        return {held.brake, held.throttle};
    return held;
}

// ---- differentials and drive ----------------------------------------------------------------------------------------------

TorqueSplit differential_split(DifferentialKind kind, float torque, float leftOmega, float rightOmega,
                               float wheelInertia, float preload, float lock, float dt) {
    const float total = finite(torque), half = 0.5f * total, step = positive(dt);
    if (kind == DifferentialKind::Open || step <= 0.0f) return {half, half};
    // What moved from the left wheel to the right one would make both turn alike in this step.
    float moved = finite((finite(leftOmega) - finite(rightOmega)) * positive(wheelInertia) / (2.0f * step));
    if (kind == DifferentialKind::LimitedSlip) {
        const float limit = positive(preload) + unit(lock) * std::fabs(total);
        moved = std::clamp(moved, -limit, limit);
    }
    return {half - moved, half + moved};
}

std::vector<float> axle_torque_shares(std::span<const std::uint8_t> drivenAxles, DriveLayout drive, float frontShare) {
    std::vector<float> shares(drivenAxles.size(), 0.0f);
    int driven = 0;
    for (std::uint8_t d : drivenAxles) driven += d ? 1 : 0;
    if (driven == 0) return shares;
    const bool split = drive == DriveLayout::All && driven > 1 && drivenAxles[0];
    for (std::size_t i = 0; i < shares.size(); ++i) {
        if (!drivenAxles[i]) continue;
        if (split)
            shares[i] = i == 0 ? unit(frontShare) : (1.0f - unit(frontShare)) / float(driven - 1);
        else
            shares[i] = 1.0f / float(driven);
    }
    return shares;
}

// ---- where the wheels are -------------------------------------------------------------------------------------------------

std::vector<WheelSlot> wheel_layout(std::span<const WheelPlacement> wheels, DriveLayout drive) {
    std::vector<WheelSlot> slots(wheels.size());
    if (wheels.empty()) return slots;
    std::vector<std::size_t> order(wheels.size());
    std::iota(order.begin(), order.end(), std::size_t{0});
    std::stable_sort(order.begin(), order.end(),
                     [&](std::size_t a, std::size_t b) { return finite(wheels[a].z) < finite(wheels[b].z); });
    // Groups along the vehicle, front (most negative z) first.
    int group = 0;
    for (std::size_t begin = 0; begin < order.size(); ++group) {
        const float start = finite(wheels[order[begin]].z);
        std::size_t end = begin + 1;
        while (end < order.size() && finite(wheels[order[end]].z) - start <= kAxleGroupDistance) ++end;
        int explicitAxle = -1;
        for (std::size_t i = begin; i < end && explicitAxle < 0; ++i) explicitAxle = wheels[order[i]].axle;
        for (std::size_t i = begin; i < end; ++i) {
            const std::size_t w = order[i];
            slots[w].axle = wheels[w].axle >= 0 ? wheels[w].axle : (explicitAxle >= 0 ? explicitAxle : group);
        }
        begin = end;
    }
    int front = slots[0].axle, back = slots[0].axle;
    for (const WheelSlot& s : slots) {
        front = std::min(front, s.axle);
        back = std::max(back, s.axle);
    }
    const bool single = front == back;
    const auto role = [](WheelRole said, bool automatic) {
        return said == WheelRole::Auto ? automatic : said == WheelRole::Yes;
    };
    for (std::size_t i = 0; i < wheels.size(); ++i) {
        const float x = finite(wheels[i].x);
        WheelSlot& s = slots[i];
        s.side = x < -kWheelSideDistance ? -1 : (x > kWheelSideDistance ? 1 : 0);
        const bool isFront = s.axle == front;
        const bool automaticDrive =
            single || drive == DriveLayout::All || (drive == DriveLayout::Front ? isFront : !isFront);
        s.steered = role(wheels[i].steered, isFront);
        s.driven = role(wheels[i].driven, automaticDrive);
        s.handbrake = role(wheels[i].handbrake, single || !isFront);
    }
    return slots;
}

// ---- steering -------------------------------------------------------------------------------------------------------------

float steering_limit(float maxAngle, float highSpeedAngle, float fadeSpeed, float speed) {
    const float most = positive(maxAngle), least = std::min(positive(highSpeedAngle), most);
    const float t = positive(fadeSpeed) > 0.0f ? unit(std::fabs(finite(speed)) / fadeSpeed) : 1.0f;
    return most + (least - most) * t;
}

float steering_step(float current, float target, float rate, float dt) {
    const float from = finite(current), step = positive(rate) * positive(dt);
    return from + std::clamp(finite(target) - from, -step, step);
}

SteeringGeometry steering_geometry(std::span<const WheelPlacement> wheels, std::span<const WheelSlot> slots) {
    SteeringGeometry g;
    const std::size_t n = std::min(wheels.size(), slots.size());
    float fixedSum = 0.0f, allSum = 0.0f;
    int fixed = 0;
    for (std::size_t i = 0; i < n; ++i) {
        allSum += finite(wheels[i].z);
        if (slots[i].steered) continue;
        fixedSum += finite(wheels[i].z);
        ++fixed;
    }
    if (n == 0) return g;
    g.turnZ = fixed > 0 ? fixedSum / float(fixed) : allSum / float(n);
    for (std::size_t i = 0; i < n; ++i)
        if (slots[i].steered) g.wheelbase = std::max(g.wheelbase, std::fabs(g.turnZ - finite(wheels[i].z)));
    return g;
}

float ackermann_angle(float angle, float wheelbase, float x, float ahead, float ackermann) {
    const float steer = std::clamp(finite(angle), -80.0f, 80.0f);
    if (positive(wheelbase) < 0.01f || steer == 0.0f) return steer;
    const float t = det::tan(radians(steer));
    const float along = finite(ahead) * t;
    const float same = degrees(det::atan2(along, wheelbase));
    const float centred = degrees(det::atan2(along, wheelbase - finite(x) * t));
    return std::clamp(same + (centred - same) * unit(ackermann), -89.0f, 89.0f);
}

float toe_angle(float toe, int side) { return side == 0 ? 0.0f : (side < 0 ? finite(toe) : -finite(toe)); }

float keys_ramp(float current, float raw, float rise, float fall, float dt) {
    const float to = finite(raw);
    if (to != -1.0f && to != 0.0f && to != 1.0f) return to;
    float from = finite(current);
    // The other side is reached through the middle: at `fall`, or at once without it and then at `rise`.
    if (from * to < 0.0f && positive(fall) <= 0.0f) from = 0.0f;
    const bool across = from * to < 0.0f;
    const float rate = positive(to == 0.0f || across ? fall : rise);
    if (rate <= 0.0f) return to;
    const float step = rate * positive(dt);
    return from + std::clamp((across ? 0.0f : to) - from, -step, step);
}

float assist_slip_limit(float peakSlip, float strength) {
    if (!(strength > 0.0f)) return 0.0f;
    const float peak = std::clamp(finite(peakSlip), 0.02f, 1.0f);
    return peak + (1.0f - unit(strength)) * (1.0f - peak);
}

float steer_assist(float angle, float speed, float sideSpeed, float wheelbase, float grip, float peakAngle,
                   float maxAngle, float strength) {
    const float asked = finite(angle), pace = finite(speed), base = positive(wheelbase);
    if (!(strength > 0.0f) || base <= 0.0f || pace < 5.0f) return asked;
    // It comes in over 3 m/s, so passing 5 m/s does not turn the wheels at once.
    const float s = unit(strength) * std::min((pace - 5.0f) / 3.0f, 1.0f), peak = positive(peakAngle);
    const float hold = degrees(det::atan2(base * positive(grip) * kVehicleGravity, pace * pace)) + peak;
    const float size = std::fabs(asked);
    const float kept = std::copysign(size - s * std::max(size - hold, 0.0f), asked);
    const float slide = degrees(det::atan2(finite(sideSpeed), pace));
    const float counter = s * std::copysign(std::max(std::fabs(slide) - peak, 0.0f), slide);
    const float most = std::max(positive(maxAngle), size);
    return std::clamp(kept + counter, -most, most);
}

// ---- tyres ----------------------------------------------------------------------------------------------------------------

bool tyre_preset(std::string_view name, TyreCurve& out) {
    for (const TyrePreset& t : kTyres) {
        if (name != t.name) continue;
        out.longitudinal = {t.longPeak, t.longSlide};
        out.lateral = {t.latPeak, t.latSlide};
        out.loadSensitivity = t.loadSensitivity;
        out.looseGrip = t.looseGrip;
        return true;
    }
    return false;
}

const std::vector<std::string>& tyre_preset_names() {
    static const std::vector<std::string> names = [] {
        std::vector<std::string> out;
        out.reserve(std::size(kTyres));
        for (const TyrePreset& t : kTyres) out.emplace_back(t.name);
        return out;
    }();
    return names;
}

float tyre_curve_at(std::span<const Vec2> points, float slip) {
    const float at = positive(slip);
    Vec2 from{0.0f, 0.0f};
    for (const Vec2& to : points) {
        if (at <= to.x) {
            const float span = to.x - from.x;
            return span > 0.0f ? from.y + (to.y - from.y) * ((at - from.x) / span) : to.y;
        }
        from = to;
    }
    return from.y;
}

float tyre_curve_peak(std::span<const Vec2> points) {
    Vec2 best{0.0f, 0.0f};
    for (const Vec2& p : points)
        if (p.y > best.y) best = p;
    return best.x;
}

float surface_grip(float grip, float loose, float tyreLooseGrip) {
    return positive(positive(grip) * (1.0f + unit(loose) * (positive(tyreLooseGrip) - 1.0f)));
}

float slip_ratio(float wheelSpeed, float groundSpeed) {
    const float ground = finite(groundSpeed);
    return (finite(wheelSpeed) - ground) / std::max(std::fabs(ground), 1.0f);
}

float slip_angle(float forwardSpeed, float sideSpeed) {
    return degrees(det::atan2(finite(sideSpeed), std::max(std::fabs(finite(forwardSpeed)), 1.0f)));
}

TyreForce tyre_force(const TyreCurve& curve, float slipRatio, float slipAngleDeg, float load, float nominalLoad,
                     float grip) {
    TyreForce force;
    const float weight = positive(load);
    if (weight <= 0.0f) return force;
    float peakX = tyre_curve_peak(curve.longitudinal), peakY = tyre_curve_peak(curve.lateral);
    if (peakX <= 0.0f) peakX = 0.1f;
    if (peakY <= 0.0f) peakY = 8.0f;
    const float sx = std::clamp(finite(slipRatio) / peakX, -1e4f, 1e4f);
    const float sy = std::clamp(finite(slipAngleDeg) / peakY, -1e4f, 1e4f);
    const float s = std::sqrt(sx * sx + sy * sy);
    if (s < 1e-6f) return force;
    const float nominal = positive(nominalLoad);
    const float sensitivity =
        nominal > 0.0f ? std::clamp(1.0f - positive(curve.loadSensitivity) * (weight / nominal - 1.0f), 0.5f, 1.5f)
                       : 1.0f;
    const float pressed = weight * sensitivity * positive(grip);
    force.longitudinal = tyre_curve_at(curve.longitudinal, s * peakX) * pressed * (sx / s);
    force.lateral = -tyre_curve_at(curve.lateral, s * peakY) * pressed * (sy / s);
    return force;
}

// ---- aerodynamics ---------------------------------------------------------------------------------------------------------

float aero_drag(float dragArea, float speed) {
    const float v = finite(speed);
    return 0.5f * kAirDensity * positive(dragArea) * v * v;
}

Downforce aero_downforce(float area, float balance, float speed) {
    const float total = aero_drag(area, speed), front = total * unit(balance);
    return {front, total - front};
}

// ---- suspension -----------------------------------------------------------------------------------------------------------

Suspension suspension_setup(float frequency, float bumpRatio, float reboundRatio, float travel, float bumpStop,
                            float cornerMass) {
    Suspension s;
    const float f = positive(frequency), m = positive(cornerMass);
    const float w = kTau * f;
    s.stiffness = m * w * w;
    s.bumpDamping = 2.0f * positive(bumpRatio) * m * w;
    s.reboundDamping = 2.0f * positive(reboundRatio) * m * w;
    s.sag = w > 0.0f ? kVehicleGravity / (w * w) : 0.0f;
    s.travel = positive(travel);
    s.bumpStop = std::min(positive(bumpStop), s.travel);
    return s;
}

float suspension_force(const Suspension& s, float compression, float velocity) {
    const float x = positive(compression);
    if (x <= 0.0f) return 0.0f;
    const float v = finite(velocity);
    float force = s.stiffness * x + (v > 0.0f ? s.bumpDamping : s.reboundDamping) * v;
    const float stop = x - (s.travel - s.bumpStop);
    if (stop > 0.0f) force += 5.0f * s.stiffness * stop;
    return positive(force);
}

float suspension_step_ratio(float frequency, float dt) {
    const float a = kTau * positive(frequency) * positive(dt);
    return a * a;
}

float suspension_max_frequency(float dt) {
    const float step = positive(dt);
    return step > 0.0f ? std::sqrt(kSuspensionStepLimit) / (kTau * step) : 0.0f;
}

std::vector<float> corner_masses(std::span<const Vec2> wheels, Vec2 centreOfMass, float mass) {
    const std::size_t n = wheels.size();
    std::vector<float> out(n, 0.0f);
    const float total = positive(mass);
    if (n == 0 || total <= 0.0f) return out;
    float meanX = 0.0f, meanZ = 0.0f;
    for (const Vec2& w : wheels) {
        meanX += finite(w.x);
        meanZ += finite(w.y);
    }
    meanX /= float(n);
    meanZ /= float(n);
    float xx = 0.0f, xz = 0.0f, zz = 0.0f;
    for (const Vec2& w : wheels) {
        const float x = finite(w.x) - meanX, z = finite(w.y) - meanZ;
        xx += x * x;
        xz += x * z;
        zz += z * z;
    }
    // share_i = m/n + q_i . k, with q the positions about their mean: (sum q q^T) k = m (com - mean).
    const float rx = total * (finite(centreOfMass.x) - meanX), rz = total * (finite(centreOfMass.y) - meanZ);
    float kx = 0.0f, kz = 0.0f;
    const float det = xx * zz - xz * xz, trace = xx + zz;
    if (det > 1e-4f * trace * trace) {
        kx = (rx * zz - rz * xz) / det;
        kz = (rz * xx - rx * xz) / det;
    } else if (trace > 1e-6f) {
        // The wheels are in one line: only the balance along it can be met.
        float ux = xx >= zz ? xx : xz, uz = xx >= zz ? xz : zz;
        const float length = std::sqrt(ux * ux + uz * uz);
        ux /= length;
        uz /= length;
        const float along = (rx * ux + rz * uz) / trace;
        kx = ux * along;
        kz = uz * along;
    }
    float sum = 0.0f;
    for (std::size_t i = 0; i < n; ++i) {
        const float x = finite(wheels[i].x) - meanX, z = finite(wheels[i].y) - meanZ;
        out[i] = positive(total / float(n) + x * kx + z * kz);
        sum += out[i];
    }
    if (!(sum > 0.0f)) {
        out.assign(n, total / float(n));
        return out;
    }
    // Every wheel keeps a tenth of an even share, or the axle a far load lifts would have no spring at all; the rest is
    // split in proportion to what each has above that.
    const float least = 0.1f * total / float(n);
    float above = 0.0f;
    for (float share : out) above += std::max(share * (total / sum) - least, 0.0f);
    const float scale = above > 0.0f ? (total - least * float(n)) / above : 0.0f;
    for (float& share : out) share = least + std::max(share * (total / sum) - least, 0.0f) * scale;
    return out;
}

}  // namespace fa
