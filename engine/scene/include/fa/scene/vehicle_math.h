// The pure maths of a wheeled vehicle: engine, clutch, gearbox, differentials, tyres, steering, aerodynamics and suspension.
// Every function answers from its arguments alone (no World, no state of its own), in fa::det maths, so the same inputs
// give the same bits on every machine. The components are in fa/scene/vehicle.h; docs/VEHICLES.md explains the model.
//
// Conventions: forward is -Z of the vehicle, +X its right. Angles the functions take and return are degrees, positive to
// the right. Engine and wheel speeds named "omega" are rad/s, those named "rpm" revolutions per minute. SI units.
//
// Numbers that are not finite or make no sense are clamped or give zero: nothing here fails or returns NaN for them.
#pragma once

#include <cstddef>
#include <cstdint>
#include <span>
#include <string>
#include <string_view>
#include <vector>

#include "fa/core/math.h"

namespace fa {

inline constexpr int kVehicleMaxCurvePoints = 64;   // points of a torque or tyre curve
inline constexpr int kVehicleMaxGears = 16;         // forward gears
inline constexpr int kVehicleMaxWheels = 64;        // wheels of one vehicle
inline constexpr float kAirDensity = 1.225f;        // kg/m^3
inline constexpr float kVehicleGravity = 9.81f;     // m/s^2, what the suspension's rest position is worked out with
inline constexpr float kAxleGroupDistance = 0.3f;   // m: wheels this close along the vehicle are one axle
inline constexpr float kWheelSideDistance = 0.05f;  // m: a wheel closer than this to the middle has no side
// The most (2 pi f dt)^2 of a suspension may be before the step is too long for it (at 60 Hz, f = 6.75 Hz).
inline constexpr float kSuspensionStepLimit = 0.5f;

enum class Transmission : std::int32_t { Automatic, Manual };
enum class DriveLayout : std::int32_t { Front, Rear, All };
enum class DifferentialKind : std::int32_t { Open, LimitedSlip, Locked };
// What a Wheel says about being steered, driven or braked by the handbrake: Auto follows its axle.
enum class WheelRole : std::int32_t { Auto, Yes, No };

float rpm_to_omega(float rpm);
float omega_to_rpm(float omega);

// ---- engine and clutch ----------------------------------------------------------------------------------------------------

// The y of a curve given as points (x ascending) at `x`, linear between points; before the first and after the last the
// curve holds. No points: 0.
float vehicle_curve_at(std::span<const Vec2> points, float x);

// The torque (Nm) on the engine's shaft at `rpm` with the pedal at `throttle` (0..1): the curve (rpm, Nm) times the pedal,
// less the engine braking (`braking` Nm at `maxRpm`, in proportion to rpm) times what the pedal does not take up. At and
// above `maxRpm` the curve gives nothing (the limiter).
float engine_torque(std::span<const Vec2> curve, float rpm, float throttle, float maxRpm, float braking);

// The pedal the idle governor lets through: `throttle`, or more when `rpm` is under `idleRpm` (all of it a quarter below).
float idle_throttle(float rpm, float idleRpm, float throttle);

// How much the automatic clutch takes up, 0..1. It bites from idle to 1.6 times idle by the faster of the engine and the
// gearbox, so a standing car idles free, revving pulls it away and it stays engaged while rolling. `pedal` (0..1) lets it
// go and it is out while `shifting`. An idle of 0 (an electric motor) is engaged at any speed.
float clutch_engagement(float engineRpm, float gearboxRpm, float idleRpm, float pedal, bool shifting);

// The torque (Nm) the clutch passes from the engine to the gearbox in this step: what brings both speeds together in `dt`,
// limited to `capacity * engagement`. Positive drives the gearbox (and holds the engine back). Stable for any step.
float clutch_torque(float engineOmega, float gearboxOmega, float engineInertia, float gearboxInertia, float capacity,
                    float engagement, float dt);

// ---- gearbox --------------------------------------------------------------------------------------------------------------

struct GearboxSettings {
    std::span<const float> gears;  // forward ratios, first gear first
    float reverseRatio = 3.4f;
    float finalDrive = 3.7f;
    Transmission transmission = Transmission::Automatic;
    float shiftUpRpm = 5800.0f;
    float shiftDownRpm = 2200.0f;
    float shiftTime = 0.25f;  // s without drive while a gear changes
    bool autoReverse = true;  // automatic: the brake at a standstill engages reverse, the throttle there drive
};

// Engine turns per wheel turn in `gear` (-1 reverse, 0 neutral, 1..n), final drive included: negative in reverse, 0 in
// neutral or for a gear the box does not have.
float gear_ratio(const GearboxSettings& box, int gear);

struct GearState {
    int gear = 0;        // engaged: -1, 0, 1..n
    int target = 0;      // the gear a shift in progress is going to
    float timer = 0.0f;  // s left of the shift; 0 = none
};

struct ShiftInput {
    int request = 1;        // the driver's: -1 reverse, 0 neutral, 1..n (automatic: any positive number is "drive")
    float throttle = 0.0f;  // the pedals as the driver holds them, 0..1
    float brake = 0.0f;
    float wheelRpm = 0.0f;  // mean speed of the driven wheels, positive forwards
    float speed = 0.0f;     // of the vehicle along its forward axis, m/s
    float pace = 0.0f;      // of the vehicle in any direction, m/s: one that slides sideways has not stopped
};

// One step of the gearbox. A shift takes shiftTime (from neutral it is immediate); the gear engaged stays the old one until
// it ends. A manual box goes to the gear asked for. An automatic one in drive shifts up above shiftUpRpm and down below
// shiftDownRpm, never into a gear that would send it straight back.
GearState shift_step(const GearboxSettings& box, GearState state, const ShiftInput& in, float dt);

struct Pedals {
    float throttle = 0.0f;
    float brake = 0.0f;
};

// The pedals that drive: in an automatic with autoReverse, engaged in reverse while the driver asks for drive, the brake
// pedal drives and the throttle brakes. Otherwise as held.
Pedals gear_pedals(const GearboxSettings& box, int gear, int request, float throttle, float brake);

// ---- differentials and drive ----------------------------------------------------------------------------------------------

struct TorqueSplit {
    float left = 0.0f;
    float right = 0.0f;
};

// Splits an axle's `torque` between its two wheels. Open: half each. Limited slip: torque moves from the faster wheel to the
// slower, at most preload + lock * |torque|, and never more than would make both turn alike in `dt`. Locked: what makes
// both turn alike in `dt`. The sum is always `torque`, and the split never puts in more power than the engine gave.
TorqueSplit differential_split(DifferentialKind kind, float torque, float leftOmega, float rightOmega,
                               float wheelInertia, float preload, float lock, float dt);

// The share of the drive torque of each axle (front first) given which have driven wheels. With DriveLayout::All and a
// driven front axle, it gets `frontShare` and the other driven axles split the rest; else the driven axles split alike.
std::vector<float> axle_torque_shares(std::span<const std::uint8_t> drivenAxles, DriveLayout drive, float frontShare);

// ---- where the wheels are -------------------------------------------------------------------------------------------------

struct WheelPlacement {
    float x = 0.0f;  // in the vehicle's space, m (+X right)
    float z = 0.0f;  // (-Z forward)
    int axle = -1;   // -1 = work it out
    WheelRole steered = WheelRole::Auto;
    WheelRole driven = WheelRole::Auto;
    WheelRole handbrake = WheelRole::Auto;
};

struct WheelSlot {
    int axle = 0;  // 0 = the front one
    int side = 0;  // -1 left, 1 right, 0 in the middle
    bool steered = false;
    bool driven = false;
    bool handbrake = false;
};

// The axle, side and roles of each wheel. Wheels within kAxleGroupDistance along the vehicle are one axle, numbered front
// to back; an explicit axle wins. Auto: the front axle steers; drive Front drives it, Rear every other one and All all of
// them; the handbrake holds every axle but the front one. With a single axle it is driven and braked whatever the layout.
std::vector<WheelSlot> wheel_layout(std::span<const WheelPlacement> wheels, DriveLayout drive);

// ---- steering -------------------------------------------------------------------------------------------------------------

// The most the steered wheels may turn at `speed` (m/s): from `maxAngle` standing down to `highSpeedAngle` at
// `fadeSpeed` and above, linear in between.
float steering_limit(float maxAngle, float highSpeedAngle, float fadeSpeed, float speed);

// `current` moved towards `target` at `rate` degrees per second.
float steering_step(float current, float target, float rate, float dt);

struct SteeringGeometry {
    float turnZ = 0.0f;      // the line the vehicle turns about: the mean z of the wheels that do not steer
    float wheelbase = 0.0f;  // from that line to the steered wheel furthest from it
};
SteeringGeometry steering_geometry(std::span<const WheelPlacement> wheels, std::span<const WheelSlot> slots);

// The angle of a steered wheel at `x`, `ahead` metres in front of the turn line (negative behind: it steers the other way),
// for a steering angle of `angle` degrees. `ackermann` 0 gives every wheel of an axle the same angle, 1 points each at one
// common turn centre (the inner wheel turns more).
float ackermann_angle(float angle, float wheelbase, float x, float ahead, float ackermann);

// What toe adds to a wheel's angle: `toe` degrees of toe-in turn the front of the wheel towards the middle.
float toe_angle(float toe, int side);

// ---- driving aids ---------------------------------------------------------------------------------------------------------

// The steer input after `dt`: a `raw` of exactly -1, 0 or 1 (keys) is approached from `current` at `rise` per second, or
// at `fall` when it lets go or changes side (0 = at once); any other value (a stick, a script) is taken as it is.
float keys_ramp(float current, float raw, float rise, float fall, float dt);

// The most slip ratio ABS and traction control of `strength` allow a tyre whose grip peaks at `peakSlip`: the peak at 1,
// towards 1 (a locked wheel, or double the ground speed) as the strength goes down; 0 (no limit) when off.
float assist_slip_limit(float peakSlip, float strength);

// The road angle (degrees, positive right) the steering aid gives a steering `angle` at `speed` m/s forwards with
// `sideSpeed` m/s to the right: no further than the tyres (friction `grip`, most side force at `peakAngle` degrees) use
// at that speed, plus steering into a slide of more than the peak angle; never beyond `maxAngle`. Unchanged below 5 m/s, whole from 8.
float steer_assist(float angle, float speed, float sideSpeed, float wheelbase, float grip, float peakAngle,
                   float maxAngle, float strength);

// ---- tyres ----------------------------------------------------------------------------------------------------------------

// Friction against slip. The points are (slip, friction) with slip ascending, the curve starts at (0, 0), is linear between
// points and holds its last value. Longitudinal slip is a ratio (0.1 = the tyre's surface 10% faster than the ground),
// lateral slip an angle in degrees.
struct TyreCurve {
    std::vector<Vec2> longitudinal;
    std::vector<Vec2> lateral;
    float loadSensitivity = 0.1f;  // share of friction lost per nominal load above the nominal one
    float looseGrip = 1.0f;        // times the grip on a fully loose surface (Surface.loose)
};

// The built-in tyres: road, sport, race, offroad, truck, kart, drift, motorbike. False for another name.
bool tyre_preset(std::string_view name, TyreCurve& out);
const std::vector<std::string>& tyre_preset_names();

float tyre_curve_at(std::span<const Vec2> points, float slip);  // slip >= 0
float tyre_curve_peak(std::span<const Vec2> points);            // the slip of the most friction, 0 with no points

// The factor of a surface on a tyre: grip * (1 + loose * (looseGrip - 1)).
float surface_grip(float grip, float loose, float tyreLooseGrip);

// (wheel - ground) / max(|ground|, 1 m/s): 0 rolling freely, positive spinning, -1 locked going forwards.
float slip_ratio(float wheelSpeed, float groundSpeed);
// The angle between where the wheel points and where it goes, degrees, positive sliding to the right.
float slip_angle(float forwardSpeed, float sideSpeed);

struct TyreForce {
    float longitudinal = 0.0f;  // N along the wheel, positive drives it forwards
    float lateral = 0.0f;       // N along the wheel's right, against the slide
};

// The force of a tyre carrying `load` N. Friction falls as the load passes `nominalLoad` (and rises below it), within half
// to one and a half; `grip` is the surface's factor. Combined slip shares one friction circle: braking or driving hard
// leaves less for cornering.
TyreForce tyre_force(const TyreCurve& curve, float slipRatio, float slipAngleDeg, float load, float nominalLoad,
                     float grip);

// ---- aerodynamics ---------------------------------------------------------------------------------------------------------

// N against the motion for a drag area Cd * A (m^2) at `speed` m/s.
float aero_drag(float dragArea, float speed);

struct Downforce {
    float front = 0.0f;
    float rear = 0.0f;
};
// N pressing the car down for a lift area Cl * A (m^2), `balance` of it on the front.
Downforce aero_downforce(float area, float balance, float speed);

// ---- suspension -----------------------------------------------------------------------------------------------------------

struct Suspension {
    float stiffness = 0.0f;       // N/m
    float bumpDamping = 0.0f;     // N s/m, compressing
    float reboundDamping = 0.0f;  // N s/m, extending
    float sag = 0.0f;             // m the spring is compressed by the weight it carries standing still
    float travel = 0.0f;          // m from fully extended to fully compressed
    float bumpStop = 0.0f;        // the last m of travel, where the bump stop presses too
};

// The spring of a corner that carries `cornerMass` kg and bounces at `frequency` Hz, damped by the two ratios of critical
// damping. The sag does not depend on the mass: g / (2 pi f)^2. A wheel's authored position is the one at rest (sag).
Suspension suspension_setup(float frequency, float bumpRatio, float reboundRatio, float travel, float bumpStop,
                            float cornerMass);

// N the suspension pushes with at `compression` m from fully extended, compressing at `velocity` m/s (negative
// extending). The bump stop is five times as stiff as the spring. Never pulls.
float suspension_force(const Suspension& s, float compression, float velocity);

// (2 pi f dt)^2, what kSuspensionStepLimit bounds.
float suspension_step_ratio(float frequency, float dt);
// The highest frequency that stays within the limit at this step.
float suspension_max_frequency(float dt);

// The share of `mass` each wheel carries standing still, from their positions (x, z) and the centre of mass (x, z): the
// most even shares whose weights balance about it. Wheels in one line (a motorbike) balance along the line only. Every
// wheel carries at least a tenth of an even share, so one that would have to pull still gets a spring.
std::vector<float> corner_masses(std::span<const Vec2> wheels, Vec2 centreOfMass, float mass);

}  // namespace fa
