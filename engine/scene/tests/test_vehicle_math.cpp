// M122: the pure maths of a wheeled vehicle (fa/scene/vehicle_math.h) and the ground surfaces (fa/scene/surface.h),
// each against figures worked out by hand.
#include <doctest.h>

#include <cmath>
#include <cstdint>
#include <limits>
#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/scene/surface.h"
#include "fa/scene/vehicle_math.h"

using namespace fa;

namespace {

constexpr float kNaN = std::numeric_limits<float>::quiet_NaN();
constexpr float kInf = std::numeric_limits<float>::infinity();

doctest::Approx near_to(double v) { return doctest::Approx(v).epsilon(0.001); }

// A car with a 1.6 m track and a 2.6 m wheelbase: front left, front right, rear left, rear right.
std::vector<WheelPlacement> car_wheels() { return {{-0.8f, -1.3f}, {0.8f, -1.3f}, {-0.8f, 1.3f}, {0.8f, 1.3f}}; }

}  // namespace

TEST_CASE("vehicle math: engine curve, braking, limiter and idle") {
    CHECK(rpm_to_omega(60.0f) == near_to(6.283185));
    CHECK(omega_to_rpm(rpm_to_omega(3210.0f)) == near_to(3210.0));

    const std::vector<Vec2> curve = {{1000, 100}, {3000, 200}};
    CHECK(vehicle_curve_at(curve, 500) == near_to(100));
    CHECK(vehicle_curve_at(curve, 2000) == near_to(150));
    CHECK(vehicle_curve_at(curve, 5000) == near_to(200));
    CHECK(vehicle_curve_at({}, 2000) == 0.0f);
    CHECK(vehicle_curve_at(curve, kNaN) == near_to(100));

    const std::vector<Vec2> flat = {{1000, 200}, {6000, 200}};
    CHECK(engine_torque(flat, 3000, 1.0f, 6000, 60) == near_to(200));
    CHECK(engine_torque(flat, 3000, 0.0f, 6000, 60) == near_to(-30));
    CHECK(engine_torque(flat, 3000, 0.5f, 6000, 60) == near_to(85));
    CHECK(engine_torque(flat, 6000, 1.0f, 6000, 60) == near_to(-60));  // the limiter cuts
    CHECK(engine_torque(flat, 3000, kNaN, 6000, 60) == near_to(-30));
    CHECK(std::isfinite(engine_torque(flat, kInf, 1.0f, 0.0f, kInf)));

    CHECK(idle_throttle(1000, 800, 0.2f) == near_to(0.2));
    CHECK(idle_throttle(700, 800, 0.0f) == near_to(0.5));
    CHECK(idle_throttle(0, 800, 0.0f) == near_to(1.0));
    CHECK(idle_throttle(0, 0, 0.3f) == near_to(0.3));
}

TEST_CASE("vehicle math: the clutch bites above idle and syncs within a step") {
    CHECK(clutch_engagement(800, 0, 800, 0, false) == 0.0f);
    CHECK(clutch_engagement(1040, 0, 800, 0, false) == near_to(0.5));
    CHECK(clutch_engagement(1280, 0, 800, 0, false) == near_to(1.0));
    CHECK(clutch_engagement(800, -1280, 800, 0, false) == near_to(1.0));  // rolling backwards in gear
    CHECK(clutch_engagement(1280, 0, 800, 0.75f, false) == near_to(0.25));
    CHECK(clutch_engagement(3000, 3000, 800, 0, true) == 0.0f);
    CHECK(clutch_engagement(0, 0, 0, 0, false) == near_to(1.0));  // an electric motor

    // Inertias 0.2 and 0.2 act as 0.1: 50 rad/s apart over 0.01 s is 500 Nm.
    CHECK(clutch_torque(150, 100, 0.2f, 0.2f, 1000, 1, 0.01f) == near_to(500));
    CHECK(clutch_torque(100, 150, 0.2f, 0.2f, 1000, 1, 0.01f) == near_to(-500));
    CHECK(clutch_torque(150, 100, 0.2f, 0.2f, 300, 0.5f, 0.01f) == near_to(150));
    CHECK(clutch_torque(150, 100, 0.2f, 0.2f, 300, 0, 0.01f) == 0.0f);
    CHECK(clutch_torque(150, 100, 0.0f, 0.2f, 300, 1, 0.01f) == 0.0f);
    CHECK(clutch_torque(150, 100, 0.2f, 0.2f, 300, 1, 0.0f) == 0.0f);
    CHECK(std::isfinite(clutch_torque(kNaN, kInf, 0.2f, 0.2f, 300, 1, 0.01f)));
}

TEST_CASE("vehicle math: gear ratios and manual shifts") {
    const std::vector<float> gears = {3.0f, 2.0f, 1.0f};
    GearboxSettings box;
    box.gears = gears;
    box.reverseRatio = 3.0f;
    box.finalDrive = 4.0f;
    box.transmission = Transmission::Manual;
    box.shiftTime = 0.2f;
    CHECK(gear_ratio(box, 1) == near_to(12));
    CHECK(gear_ratio(box, 3) == near_to(4));
    CHECK(gear_ratio(box, -1) == near_to(-12));
    CHECK(gear_ratio(box, 0) == 0.0f);
    CHECK(gear_ratio(box, 4) == 0.0f);

    ShiftInput in;
    in.request = 1;
    GearState s = shift_step(box, {}, in, 0.1f);
    CHECK(s.gear == 1);  // from neutral at once
    in.request = 2;
    s = shift_step(box, s, in, 0.1f);
    CHECK(s.gear == 1);
    CHECK(s.target == 2);
    CHECK(s.timer == near_to(0.2));
    s = shift_step(box, s, in, 0.1f);
    CHECK(s.gear == 1);
    s = shift_step(box, s, in, 0.1f);
    CHECK(s.gear == 2);
    CHECK(s.timer == 0.0f);
    in.request = 9;  // more than the box has
    s = shift_step(box, s, in, 0.1f);
    CHECK(s.target == 3);
    in.request = -5;
    s = shift_step(box, {3, 3, 0.0f}, in, 0.1f);
    CHECK(s.target == -1);
    // A state out of range (a hand-edited save) is brought back.
    s = shift_step(box, {40, -7, 0.0f}, in, 0.1f);
    CHECK(s.gear <= 3);
    CHECK(s.target >= -1);
}

TEST_CASE("vehicle math: the automatic box shifts, holds back and reverses") {
    const std::vector<float> gears = {3.0f, 2.0f, 1.0f};
    GearboxSettings box;
    box.gears = gears;
    box.reverseRatio = 3.0f;
    box.finalDrive = 4.0f;  // overall 12, 8, 4
    box.shiftTime = 0.0f;

    ShiftInput in;
    in.throttle = 1.0f;
    in.speed = 10.0f;
    in.wheelRpm = 500;  // 6000 rpm in first, 4000 in second
    CHECK(shift_step(box, {1, 1, 0}, in, 0.1f).gear == 2);
    in.wheelRpm = 450;  // 5400: not yet
    CHECK(shift_step(box, {1, 1, 0}, in, 0.1f).gear == 1);
    in.wheelRpm = 500;  // 2000 rpm in third, 4000 in second
    CHECK(shift_step(box, {3, 3, 0}, in, 0.1f).gear == 2);
    in.wheelRpm = 800;  // 6400 rpm in second, but third would be 3200: up
    CHECK(shift_step(box, {2, 2, 0}, in, 0.1f).gear == 3);

    // A wide step the box must not take: the next gear would be under shiftDownRpm.
    box.shiftDownRpm = 5000;
    in.wheelRpm = 500;
    CHECK(shift_step(box, {1, 1, 0}, in, 0.1f).gear == 1);
    box.shiftDownRpm = 2200;

    // Braking while moving stays in gear; at a standstill it reverses, where the brake drives.
    in = {};
    in.brake = 1.0f;
    in.speed = 8.0f;
    in.wheelRpm = 250;
    CHECK(shift_step(box, {1, 1, 0}, in, 0.1f).gear == 1);
    in.speed = 0.0f;
    in.wheelRpm = 0.0f;
    in.pace = 20.0f;  // sliding sideways is not standing still
    CHECK(shift_step(box, {1, 1, 0}, in, 0.1f).gear == 1);
    in.pace = 0.0f;
    CHECK(shift_step(box, {1, 1, 0}, in, 0.1f).gear == -1);
    CHECK(gear_pedals(box, -1, 1, 0.0f, 1.0f).throttle == 1.0f);
    CHECK(gear_pedals(box, -1, 1, 0.0f, 1.0f).brake == 0.0f);
    CHECK(gear_pedals(box, -1, -1, 1.0f, 0.0f).throttle == 1.0f);  // reverse asked for: pedals as held
    CHECK(gear_pedals(box, 1, 1, 0.7f, 0.0f).throttle == near_to(0.7));
    in.brake = 0.0f;
    CHECK(shift_step(box, {-1, -1, 0}, in, 0.1f).gear == -1);  // no pedal: stays
    in.throttle = 1.0f;
    CHECK(shift_step(box, {-1, -1, 0}, in, 0.1f).gear == 1);

    box.autoReverse = false;
    in = {};
    in.brake = 1.0f;
    CHECK(shift_step(box, {1, 1, 0}, in, 0.1f).gear == 1);
    CHECK(shift_step(box, {-1, -1, 0}, in, 0.1f).gear == 1);  // drive asked for
    CHECK(gear_pedals(box, -1, 1, 0.0f, 1.0f).brake == 1.0f);
    in.request = 0;
    CHECK(shift_step(box, {2, 2, 0}, in, 0.1f).gear == 0);
    in.request = -1;
    CHECK(shift_step(box, {0, 0, 0}, in, 0.1f).gear == -1);
}

TEST_CASE("vehicle math: differentials split the torque and never add power") {
    const TorqueSplit open = differential_split(DifferentialKind::Open, 100, 10, 20, 1, 10, 0.2f, 0.1f);
    CHECK(open.left == near_to(50));
    CHECK(open.right == near_to(50));

    // Locked: the slower wheel gets the 100 Nm, after which both turn at 20 rad/s (inertia 1, 0.1 s).
    const TorqueSplit locked = differential_split(DifferentialKind::Locked, 100, 10, 20, 1, 0, 0, 0.1f);
    CHECK(locked.left == near_to(100));
    CHECK(locked.right == doctest::Approx(0).epsilon(0.001));

    // Limited slip: at most 10 + 0.2 * 100 moves over.
    const TorqueSplit limited = differential_split(DifferentialKind::LimitedSlip, 100, 10, 20, 1, 10, 0.2f, 0.1f);
    CHECK(limited.left == near_to(80));
    CHECK(limited.right == near_to(20));

    for (DifferentialKind kind : {DifferentialKind::Open, DifferentialKind::LimitedSlip, DifferentialKind::Locked})
        for (float torque : {-300.0f, 0.0f, 250.0f})
            for (float left : {-30.0f, 0.0f, 12.0f, 90.0f})
                for (float right : {-30.0f, 5.0f, 90.0f}) {
                    const TorqueSplit t = differential_split(kind, torque, left, right, 1.2f, 40, 0.5f, 1.0f / 60);
                    CHECK(t.left + t.right == doctest::Approx(torque).epsilon(0.001));
                    const double in = double(torque) * 0.5 * (double(left) + double(right));
                    const double out = double(t.left) * double(left) + double(t.right) * double(right);
                    CHECK(out <= in + 0.5);
                }

    const TorqueSplit hostile = differential_split(DifferentialKind::Locked, kNaN, kInf, 1, 1, 0, 0, 0.1f);
    CHECK(std::isfinite(hostile.left));
    CHECK(std::isfinite(hostile.right));
}

TEST_CASE("vehicle math: torque shares of the axles") {
    const std::vector<std::uint8_t> both = {1, 1}, three = {1, 1, 1}, rear = {0, 1, 1}, none = {0, 0};
    CHECK(axle_torque_shares(both, DriveLayout::All, 0.4f) == std::vector<float>{0.4f, 0.6f});
    const std::vector<float> six = axle_torque_shares(three, DriveLayout::All, 0.4f);
    CHECK(six[0] == near_to(0.4));
    CHECK(six[1] == near_to(0.3));
    CHECK(six[2] == near_to(0.3));
    CHECK(axle_torque_shares(rear, DriveLayout::Rear, 0.4f) == std::vector<float>{0.0f, 0.5f, 0.5f});
    CHECK(axle_torque_shares(rear, DriveLayout::All, 0.4f) == std::vector<float>{0.0f, 0.5f, 0.5f});
    CHECK(axle_torque_shares(none, DriveLayout::All, 0.4f) == std::vector<float>{0.0f, 0.0f});
    CHECK(axle_torque_shares({}, DriveLayout::All, 0.4f).empty());
}

TEST_CASE("vehicle math: axles, sides and roles from where the wheels are") {
    const std::vector<WheelPlacement> car = car_wheels();
    std::vector<WheelSlot> s = wheel_layout(car, DriveLayout::Front);
    REQUIRE(s.size() == 4);
    for (std::size_t i = 0; i < 4; ++i) {
        const bool front = i < 2;
        CHECK(s[i].axle == (front ? 0 : 1));
        CHECK(s[i].side == (i % 2 == 0 ? -1 : 1));
        CHECK(s[i].steered == front);
        CHECK(s[i].driven == front);
        CHECK(s[i].handbrake == !front);
    }
    s = wheel_layout(car, DriveLayout::Rear);
    CHECK_FALSE(s[0].driven);
    CHECK(s[2].driven);
    s = wheel_layout(car, DriveLayout::All);
    CHECK(s[0].driven);
    CHECK(s[3].driven);

    // A six wheeled lorry, given rear to front: two driven rear axles.
    const std::vector<WheelPlacement> lorry = {{1, 2.2f}, {1, 1.0f}, {1, -3.0f}};
    s = wheel_layout(lorry, DriveLayout::Rear);
    CHECK(s[0].axle == 2);
    CHECK(s[1].axle == 1);
    CHECK(s[2].axle == 0);
    CHECK(s[0].driven);
    CHECK(s[1].driven);
    CHECK_FALSE(s[2].driven);

    // A bike has no sides; what a wheel says beats the automatic roles.
    std::vector<WheelPlacement> bike = {{0, -0.7f}, {0, 0.7f}};
    bike[0].driven = WheelRole::Yes;
    bike[1].steered = WheelRole::Yes;
    bike[1].handbrake = WheelRole::No;
    s = wheel_layout(bike, DriveLayout::Rear);
    CHECK(s[0].side == 0);
    CHECK(s[0].driven);
    CHECK(s[1].driven);
    CHECK(s[1].steered);
    CHECK_FALSE(s[1].handbrake);

    // An explicit axle names its whole group.
    std::vector<WheelPlacement> given = car;
    given[2].axle = 3;
    s = wheel_layout(given, DriveLayout::Rear);
    CHECK(s[2].axle == 3);
    CHECK(s[3].axle == 3);

    // One axle only is driven and braked whatever the layout.
    const std::vector<WheelPlacement> barrow = {{-0.4f, 0}, {0.4f, 0}};
    for (DriveLayout drive : {DriveLayout::Front, DriveLayout::Rear}) {
        s = wheel_layout(barrow, drive);
        CHECK(s[0].driven);
        CHECK(s[1].handbrake);
    }
    CHECK(wheel_layout({}, DriveLayout::All).empty());
    const std::vector<WheelPlacement> broken = {{kNaN, kNaN}, {kInf, -kInf}};
    CHECK(wheel_layout(broken, DriveLayout::All).size() == 2);
}

TEST_CASE("vehicle math: steering limit, rate, Ackermann and toe") {
    CHECK(steering_limit(35, 10, 30, 0) == near_to(35));
    CHECK(steering_limit(35, 10, 30, 15) == near_to(22.5));
    CHECK(steering_limit(35, 10, 30, -15) == near_to(22.5));
    CHECK(steering_limit(35, 10, 30, 100) == near_to(10));
    CHECK(steering_limit(35, 10, 0, 0) == near_to(10));
    CHECK(steering_limit(35, 50, 30, 100) == near_to(35));  // never more than the most

    CHECK(steering_step(0, 10, 100, 0.05f) == near_to(5));
    CHECK(steering_step(8, 10, 100, 0.05f) == near_to(10));
    CHECK(steering_step(0, -10, 100, 0.05f) == near_to(-5));
    CHECK(steering_step(3, 10, -1, 0.05f) == near_to(3));

    const std::vector<WheelPlacement> car = car_wheels();
    const std::vector<WheelSlot> slots = wheel_layout(car, DriveLayout::Front);
    const SteeringGeometry g = steering_geometry(car, slots);
    CHECK(g.turnZ == near_to(1.3));
    CHECK(g.wheelbase == near_to(2.6));

    // 20 degrees to the right: the right wheel is the inner one, and cot(outer) - cot(inner) = track / wheelbase.
    const float inner = ackermann_angle(20, 2.6f, 0.8f, 2.6f, 1);
    const float outer = ackermann_angle(20, 2.6f, -0.8f, 2.6f, 1);
    CHECK(inner == near_to(22.286));
    CHECK(outer == near_to(18.125));
    CHECK(1.0 / std::tan(outer * 3.14159265 / 180) - 1.0 / std::tan(inner * 3.14159265 / 180) == near_to(1.6 / 2.6));
    CHECK(ackermann_angle(-20, 2.6f, -0.8f, 2.6f, 1) == near_to(-22.286));
    CHECK(ackermann_angle(20, 2.6f, 0.8f, 2.6f, 0) == near_to(20));
    CHECK(ackermann_angle(20, 2.6f, 0.0f, -2.6f, 1) == near_to(-20));  // rear steering turns the other way
    CHECK(ackermann_angle(0, 2.6f, 0.8f, 2.6f, 1) == 0.0f);
    CHECK(ackermann_angle(20, 0, 0.8f, 0, 1) == near_to(20));
    CHECK(std::isfinite(ackermann_angle(kNaN, 2.6f, 100.0f, 2.6f, 1)));
    CHECK(std::fabs(ackermann_angle(80, 0.5f, 5.0f, 0.5f, 1)) <= 89.0f);

    CHECK(toe_angle(1, -1) == 1.0f);
    CHECK(toe_angle(1, 1) == -1.0f);
    CHECK(toe_angle(1, 0) == 0.0f);
}

TEST_CASE("vehicle math: tyre curve, load sensitivity and combined slip") {
    TyreCurve road;
    REQUIRE(tyre_preset("road", road));
    for (const std::string& name : tyre_preset_names()) {
        TyreCurve t;
        CHECK(tyre_preset(name, t));
        CHECK(tyre_curve_peak(t.longitudinal) > 0.0f);
        CHECK(tyre_curve_peak(t.lateral) > 0.0f);
    }
    CHECK_FALSE(tyre_preset("slick", road));
    CHECK(tyre_curve_at(road.longitudinal, 0.05f) == near_to(0.525));
    CHECK(tyre_curve_at(road.longitudinal, 0.1f) == near_to(1.05));
    CHECK(tyre_curve_at(road.longitudinal, 5.0f) == near_to(0.8));
    CHECK(tyre_curve_at({}, 1.0f) == 0.0f);

    CHECK(tyre_force(road, 0.1f, 0, 4000, 4000, 1).longitudinal == near_to(4200));
    CHECK(tyre_force(road, -0.1f, 0, 4000, 4000, 1).longitudinal == near_to(-4200));
    CHECK(tyre_force(road, 1.0f, 0, 4000, 4000, 1).longitudinal == near_to(3200));  // sliding
    CHECK(tyre_force(road, 0, 8, 4000, 4000, 1).lateral == near_to(-4000));
    CHECK(tyre_force(road, 0, -8, 4000, 4000, 1).lateral == near_to(4000));
    CHECK(tyre_force(road, 0.1f, 0, 8000, 4000, 1).longitudinal == near_to(7560));  // 10% less friction
    CHECK(tyre_force(road, 0.1f, 0, 2000, 4000, 1).longitudinal == near_to(2205));  // 5% more
    CHECK(tyre_force(road, 0.1f, 0, 4000, 4000, 0.5f).longitudinal == near_to(2100));

    // Braking and cornering at both peaks shares one circle.
    const TyreForce both = tyre_force(road, 0.1f, 8, 4000, 4000, 1);
    CHECK(both.longitudinal == near_to(2937.3));
    CHECK(both.lateral == near_to(-2743.2));

    CHECK(tyre_force(road, 0.1f, 8, 0, 4000, 1).longitudinal == 0.0f);
    CHECK(tyre_force(road, 0, 0, 4000, 4000, 1).lateral == 0.0f);
    const TyreForce hostile = tyre_force(TyreCurve{}, kInf, kNaN, 4000, 0, kInf);
    CHECK(std::isfinite(hostile.longitudinal));
    CHECK(std::isfinite(hostile.lateral));

    CHECK(surface_grip(0.7f, 0.7f, 1.35f) == near_to(0.8715));
    CHECK(surface_grip(1.0f, 0.0f, 1.35f) == near_to(1.0));

    CHECK(slip_ratio(11, 10) == near_to(0.1));
    CHECK(slip_ratio(0, 10) == near_to(-1));
    CHECK(slip_ratio(0.5f, 0) == near_to(0.5));
    CHECK(slip_angle(10, 10) == near_to(45));
    CHECK(slip_angle(-10, -10) == near_to(-45));
    CHECK(slip_angle(0, 0.5f) == near_to(26.565));
}

TEST_CASE("vehicle math: aerodynamics and suspension") {
    CHECK(aero_drag(0.66f, 30) == near_to(363.825));
    CHECK(aero_drag(0.66f, -30) == near_to(363.825));
    CHECK(aero_drag(-1, 30) == 0.0f);
    const Downforce d = aero_downforce(1.0f, 0.4f, 30);
    CHECK(d.front == near_to(220.5));
    CHECK(d.rear == near_to(330.75));

    const Suspension s = suspension_setup(1.6f, 0.35f, 0.55f, 0.18f, 0.04f, 350);
    CHECK(s.stiffness == near_to(35372.6));
    CHECK(s.bumpDamping == near_to(2462.9));
    CHECK(s.reboundDamping == near_to(3870.3));
    CHECK(s.sag == near_to(0.097066));
    CHECK(suspension_force(s, s.sag, 0) == near_to(350 * 9.81));  // the sag carries the weight
    CHECK(suspension_force(s, 0.05f, 0.5f) == near_to(35372.6 * 0.05 + 2462.9 * 0.5));
    CHECK(suspension_force(s, 0.05f, -0.2f) == near_to(35372.6 * 0.05 - 3870.3 * 0.2));
    CHECK(suspension_force(s, 0.16f, 0) == near_to(35372.6 * (0.16 + 5 * 0.02)));  // on the bump stop
    CHECK(suspension_force(s, 0.05f, -5) == 0.0f);                                 // never pulls
    CHECK(suspension_force(s, 0, 2) == 0.0f);                                      // in the air
    CHECK(suspension_force(s, kNaN, kNaN) == 0.0f);

    CHECK(suspension_step_ratio(1.6f, 1.0f / 60) == near_to(0.028074));
    CHECK(suspension_max_frequency(1.0f / 60) == near_to(6.752));
    CHECK(suspension_max_frequency(0) == 0.0f);
}

TEST_CASE("vehicle math: how much each wheel carries") {
    const std::vector<Vec2> car = {{-0.8f, -1.3f}, {0.8f, -1.3f}, {-0.8f, 1.3f}, {0.8f, 1.3f}};
    for (float share : corner_masses(car, {0, 0}, 1400)) CHECK(share == near_to(350));
    // The centre of mass 0.26 m towards the front: 60% on that axle.
    std::vector<float> m = corner_masses(car, {0, -0.26f}, 1400);
    CHECK(m[0] == near_to(420));
    CHECK(m[1] == near_to(420));
    CHECK(m[2] == near_to(280));
    CHECK(m[3] == near_to(280));

    const std::vector<Vec2> bike = {{0, -0.7f}, {0, 0.7f}};
    m = corner_masses(bike, {0.3f, 0.14f}, 200);
    CHECK(m[0] == near_to(80));
    CHECK(m[1] == near_to(120));
    // Past the rear wheel: the front one would have to pull.
    m = corner_masses(bike, {0, 2.0f}, 200);
    CHECK(m[0] == near_to(10));
    CHECK(m[1] == near_to(190));
    // A trailer with two axles at the back and its load far in front of them: the last one still gets a spring.
    const std::vector<Vec2> trailer = {{-1, 3}, {1, 3}, {-1, 4.3f}, {1, 4.3f}};
    m = corner_masses(trailer, {0, 0}, 8000);
    CHECK(m[2] == near_to(200));
    CHECK(m[0] + m[1] + m[2] + m[3] == near_to(8000));

    CHECK(corner_masses({}, {0, 0}, 100).empty());
    CHECK(corner_masses(bike, {0, 0}, -5) == std::vector<float>{0.0f, 0.0f});
    for (float share : corner_masses(bike, {kNaN, kInf}, 200)) CHECK(std::isfinite(share));
    const std::vector<Vec2> stacked = {{1, 1}, {1, 1}};
    for (float share : corner_masses(stacked, {0, 0}, 200)) CHECK(share == near_to(100));
}

TEST_CASE("surfaces: the built-ins and the project's own") {
    const SurfaceTable builtins;
    for (const char* name : {"asphalt", "dirt", "grass", "sand", "gravel", "snow", "ice"}) {
        const Surface* dry = builtins.find(name);
        REQUIRE(dry);
        CHECK_FALSE(dry->wet.empty());
        CHECK(builtins.find(dry->wet));
    }
    CHECK(builtins.all().size() == 14);
    CHECK(builtins.find("lava") == nullptr);
    CHECK(builtins.find("") == nullptr);
    CHECK(builtins.get("").name == "asphalt");
    CHECK(builtins.get("lava").name == "asphalt");
    CHECK(builtins.get("ice").grip < builtins.get("snow").grip);
    CHECK(builtins.get("snow").grip < builtins.get("asphalt").grip);

    const Json project = Json::parse(R"({
        "tarmacRace": {"grip": 1.2},
        "asphalt": {"grip": 0.9},
        "glaze": {"base": "ice", "wet": "tarmacRace", "markColor": "#ff0000", "sound": "audio/glaze.ogg"}
    })");
    CHECK(surface_table_problems(project).empty());
    const SurfaceTable table = surface_table(project);
    CHECK(table.all().size() == 16);
    CHECK(table.get("asphalt").grip == near_to(0.9));
    CHECK(table.get("tarmacRace").grip == near_to(1.2));
    CHECK(table.get("tarmacRace").wet == "wetAsphalt");  // from asphalt, the base of a new one
    CHECK(table.get("glaze").grip == near_to(0.12));
    CHECK(table.get("glaze").markColor.r == near_to(1.0));
    CHECK(table.get("glaze").sound == "audio/glaze.ogg");
    CHECK(surface_table(Json()).all().size() == 14);
}

TEST_CASE("surfaces: what is wrong in the project's section says where and what to write") {
    const auto only = [](const char* text) {
        const std::vector<WorldProblem> p = surface_table_problems(Json::parse(text));
        REQUIRE(p.size() == 1);
        CHECK(p[0].error);
        return p[0];
    };
    WorldProblem p = only(R"({"mud": {"grp": 0.4}})");
    CHECK(p.pointer == "/surfaces/mud/grp");
    CHECK(p.hint.find("grip") != std::string::npos);
    p = only(R"({"mud": {"base": "asfalt"}})");
    CHECK(p.pointer == "/surfaces/mud/base");
    CHECK(p.hint.find("asphalt") != std::string::npos);
    CHECK(only(R"({"mud": {"grip": "low"}})").pointer == "/surfaces/mud/grip");
    CHECK(only(R"({"mud": {"grip": 99}})").pointer == "/surfaces/mud/grip");
    CHECK(only(R"({"mud": {"markColor": 4}})").pointer == "/surfaces/mud/markColor");
    CHECK(only(R"({"mud": {"sound": 4}})").pointer == "/surfaces/mud/sound");
    p = only(R"({"mud": {"wet": "wetDrt"}})");
    CHECK(p.pointer == "/surfaces/mud/wet");
    CHECK(p.hint.find("wetDirt") != std::string::npos);
    CHECK(only(R"({"mud": 3})").pointer == "/surfaces/mud");
    CHECK(only(R"([1])").pointer == "/surfaces");

    Json many = Json::object();
    for (int i = 0; i <= kMaxSurfaces; ++i) many["s" + std::to_string(i)] = Json::object();
    CHECK(surface_table_problems(many).size() == 1);
    CHECK(surface_table(many).all().size() == 14);
    // A bad value keeps the one the entry started from.
    CHECK(surface_table(Json::parse(R"({"mud": {"grip": -1, "base": "dirt"}})")).get("mud").grip == near_to(0.7));
}

TEST_CASE("surfaces: the weather wets them and covers them in snow") {
    const SurfaceTable table = surface_table(Json::parse(R"({"race": {"grip": 1.2}, "carpet": {"wet": ""}})"));
    const auto grip = [&](const char* name, float wetness, float snow) {
        return surface_under_weather(table, name, wetness, snow).grip;
    };
    CHECK(grip("asphalt", 0, 0) == near_to(1.0));
    CHECK(grip("asphalt", 1, 0) == near_to(0.7));
    CHECK(grip("asphalt", 0.5f, 0) == near_to(0.85));
    CHECK(grip("race", 1, 0) == near_to(0.7));
    CHECK(grip("carpet", 1, 0) == near_to(1.0));
    CHECK(grip("asphalt", 0, 1) == near_to(0.35));
    CHECK(grip("ice", 0, 1) == near_to(0.12));  // snow never adds grip to what has less
    CHECK(grip("", 1, 0) == near_to(0.7));
    CHECK(grip("asphalt", kNaN, -3) == near_to(1.0));
    CHECK(grip("asphalt", 7, 0) == near_to(0.7));
    const Surface white = surface_under_weather(table, "dirt", 0, 1);
    CHECK(white.name == "dirt");
    CHECK(white.sound == "snow");
    CHECK(white.dustColor.b == near_to(table.get("snow").dustColor.b));
    CHECK(surface_under_weather(table, "sand", 1, 0).grip > table.get("sand").grip);  // wet sand is firmer
    // Rain gives no grip to a hard surface that has less than its wet form.
    const SurfaceTable slick = surface_table(Json::parse(R"({"oil": {"grip": 0.2}, "asphalt": {"grip": 0.5}})"));
    CHECK(surface_under_weather(slick, "oil", 1, 0).grip == near_to(0.2));
    CHECK(surface_under_weather(slick, "asphalt", 1, 0).grip == near_to(0.5));
}

TEST_CASE("vehicle math: driving aids, the keys' ramp, the slip limit and the steering aid") {
    // Exactly -1, 0 and 1 are keys and move at the rates; anything between is a stick and is taken as it is.
    CHECK(keys_ramp(0.0f, 1.0f, 4.0f, 8.0f, 0.1f) == near_to(0.4));
    CHECK(keys_ramp(0.9f, 1.0f, 4.0f, 8.0f, 0.1f) == 1.0f);
    CHECK(keys_ramp(1.0f, 0.0f, 4.0f, 8.0f, 0.1f) == near_to(0.2));
    CHECK(keys_ramp(0.5f, -1.0f, 4.0f, 8.0f, 0.1f) == 0.0f);  // to the middle first, at the falling rate
    CHECK(keys_ramp(1.0f, -1.0f, 4.0f, 8.0f, 0.1f) == near_to(0.2));
    CHECK(keys_ramp(0.0f, 0.6f, 4.0f, 8.0f, 0.1f) == 0.6f);
    CHECK(keys_ramp(0.0f, 1.0f, 0.0f, 8.0f, 0.1f) == 1.0f);  // no rate, no ramp
    CHECK(keys_ramp(1.0f, 0.0f, 4.0f, 0.0f, 0.1f) == 0.0f);
    CHECK(keys_ramp(-1.0f, 1.0f, 4.0f, 0.0f, 0.1f) == near_to(0.4));  // lets go at once, then rises

    CHECK(assist_slip_limit(0.1f, 0.0f) == 0.0f);
    CHECK(assist_slip_limit(0.1f, kNaN) == 0.0f);
    CHECK(assist_slip_limit(0.1f, 1.0f) == near_to(0.1));
    CHECK(assist_slip_limit(0.1f, 0.5f) == near_to(0.55));

    // Below 5 m/s and switched off it is the angle asked, to the bit.
    CHECK(steer_assist(33.0f, 4.0f, 3.0f, 2.6f, 1.0f, 8.0f, 35.0f, 1.0f) == 33.0f);
    CHECK(steer_assist(33.0f, 30.0f, 3.0f, 2.6f, 1.0f, 8.0f, 35.0f, 0.0f) == 33.0f);
    CHECK(steer_assist(3.0f, 30.0f, 0.0f, 2.6f, 1.0f, 8.0f, 35.0f, 1.0f) == 3.0f);
    // atan(2.6 x 1 x 9.81 / 30^2) = 1.62 degrees, plus the 8 of the tyre's peak.
    CHECK(steer_assist(33.0f, 30.0f, 0.0f, 2.6f, 1.0f, 8.0f, 35.0f, 1.0f) == near_to(9.623));
    CHECK(steer_assist(-33.0f, 30.0f, 0.0f, 2.6f, 1.0f, 8.0f, 35.0f, 1.0f) == near_to(-9.623));
    CHECK(steer_assist(33.0f, 30.0f, 0.0f, 2.6f, 1.0f, 8.0f, 35.0f, 0.5f) == near_to(21.31));
    // It comes in without a jump.
    CHECK(steer_assist(33.0f, 5.0f, 3.0f, 2.6f, 1.0f, 8.0f, 35.0f, 1.0f) == 33.0f);
    CHECK(std::fabs(steer_assist(35.0f, 5.05f, 0.0f, 1.0f, 0.3f, 8.0f, 35.0f, 1.0f) - 35.0f) < 1.0f);
    // Sliding at 20 degrees to the right: the 12 past the peak are steered into it.
    const float side = 30.0f * std::tan(20.0f * 3.14159265f / 180.0f);
    CHECK(steer_assist(0.0f, 30.0f, side, 2.6f, 1.0f, 8.0f, 35.0f, 1.0f) == near_to(12.0));
    CHECK(steer_assist(0.0f, 30.0f, -side, 2.6f, 1.0f, 8.0f, 35.0f, 1.0f) == near_to(-12.0));
    CHECK(steer_assist(0.0f, 30.0f, 100.0f, 2.6f, 1.0f, 8.0f, 35.0f, 1.0f) == 35.0f);
}
