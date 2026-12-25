#pragma once
// Wheels on 3D rigid bodies: a wheel is a constraint of the 3D solver, not a body and not a component of its own. The
// runtime hands the set over before each step (Physics::set_wheels) and reads what happened after it
// (Physics::wheel_states). The solver casts once per step under every wheel and then, in each sub-step, solves a soft
// suspension row along the ground's normal and two friction rows (along the wheel and across it) inside one friction
// ellipse, together with the wheel's spin, so a stopped wheel with its brake on is static friction: a car holds on a
// slope without creeping and without trembling.
//
// What the solver does with what it is handed:
//  - The chassis is a dynamic RigidBody3D; a disabled, static or kinematic one gets no wheels. The forces act at the
//    contact point, so braking pitches the chassis and cornering rolls it about its centre of mass
//    (RigidBody3D.centerOfMass). A dynamic body under a wheel takes the opposite impulses; the velocity of a moving or
//    kinematic ground counts. A kinematic platform moved by writing its Transform does not carry a vehicle: move it
//    with RigidBody3D.velocity.
//  - The cast starts `radius` above the anchor, so a wheel that landed a little inside the ground still finds it. It
//    ignores triggers, the chassis with its child entities, and what the chassis does not collide with (layers, masks,
//    noCollideGroup). A surface steeper than about 72 degrees to the suspension axis is a wall, not ground; a sphere that
//    presses a wall looks for the floor of that same collider with a ray down the axis. The ground is
//    cast once per step: at speed a wheel can pass over a kerb shorter than what it travels in one step.
//  - A chassis that nothing drives sleeps, and its wheels do not wake it. A changed input (torque, steering, anchor,
//    suspension), a wheel added or removed, a push, or ground that moved, woke or was edited does.
//  - A body with wheels, and the chain of bodies jointed to it, has no chain drag (RigidBody3D.chainDrag).
//  - Everything is deterministic: wheels are solved in the order of their entity ids, whatever order they came in.
#include <cstddef>
#include <cstdint>

#include "fa/core/math.h"
#include "fa/core/types.h"
#include "fa/scene/vehicle.h"  // WheelCast
#include "fa/scene/vehicle_math.h"

namespace fa {

// At most this many wheels are simulated in a step; the rest of a longer list is ignored.
inline constexpr std::size_t kMaxWheelConstraints = 4096;

// One wheel for one step. Lengths are metres of the world (the caller applies the chassis's scale); directions and the
// anchor are in the chassis entity's axes. Values that are not finite or out of any sensible range are clamped, and a
// wheel without usable axes is left out.
struct WheelConstraint {
    Entity wheel;    // who this is: the solver keeps its state under it, and results carry it
    Entity chassis;  // the entity with the RigidBody3D
    // The centre of the wheel with the suspension fully compressed, from the chassis entity's position.
    Vec3 anchor;
    Vec3 up{0.0f, 1.0f, 0.0f};        // the suspension axis: the wheel travels from the anchor along -up
    Vec3 forward{0.0f, 0.0f, -1.0f};  // where the wheel rolls (turned by the steering)
    float restLength = 0.18f;         // m from the anchor to the wheel's centre with the spring fully extended
    float radius = 0.32f;
    // Ray: a line down the suspension axis. Sphere: a ball of `radius` swept down it, which rounds off edges and kerbs.
    WheelCast cast = WheelCast::Ray;
    // Spring, bump and rebound damping, travel and bump stop (suspension_setup makes one from a frequency). The force at
    // `compression` m from fully extended is suspension_force's; its sag field is not used.
    Suspension suspension;
    Entity antiRollPartner;          // the other wheel of the axle (of the same chassis), or null
    float antiRollStiffness = 0.0f;  // N per m of difference in compression between the two
    // The wheel this one is tied to by a differential (of the same chassis), or null. Only one of the two names the other.
    Entity lockPartner;
    float lockTorque =
        0.0f;  // Nm >= 0: the most the differential moves from one to the other to keep them turning alike
    // rad/s: how much faster than its lockPartner the differential turns this wheel (a tracked vehicle's steering).
    float lockSpeed = 0.0f;
    bool lockSum = false;  // the two speeds add up to lockSpeed instead: 0 runs them against each other
    // Wheels of one chassis that name the same wheel here (that wheel names itself) turn as one, like the wheels under
    // a track: their inertias, drive and brakes add up, what any of them grips acts on all, and each tyre grips along
    // and across its wheel apart (no friction ellipse; ABS and traction control do not apply). Null: its own spin.
    Entity spinPartner;
    float driveTorque = 0.0f;  // Nm, positive drives forwards
    // Nm >= 0, against the spin whichever way it goes: the brakes, and any drag that stops at standstill.
    float brakeTorque = 0.0f;
    float inertia = 1.0f;       // kg m^2 about the axle
    float angularSpeed = 0.0f;  // rad/s, positive rolling forwards: what the last step returned
    TyreCurve tyre;
    float nominalLoad = 0.0f;  // N: friction falls as the load passes it (tyre_force); 0 = no load sensitivity
    // ABS and traction control: the most slip ratio the brake may drag the wheel to, and the engine may spin it to.
    // 0 = no limit. A limited tyre gives up to 60 % of its side grip to steering before the rest.
    float antiLockSlip = 0.0f;
    float tractionSlip = 0.0f;
    float grip = 1.0f;  // times the tyre's friction: the surface under it (surface_grip)
};

// What a step did with one wheel. A wheel of a sleeping chassis keeps what it had when the chassis fell asleep.
struct WheelState {
    Entity wheel;
    Entity chassis;
    bool grounded = false;
    Entity ground;  // the collider under the wheel (terrain, voxel volume, body...): look its surface up with it
    Vec3 point;     // where the wheel touches, world
    Vec3 normal;    // of the ground there, world
    float compression = 0.0f;   // m from fully extended
    float load = 0.0f;          // N the suspension pushed with, mean over the step
    float slipRatio = 0.0f;     // as slip_ratio
    float slipAngle = 0.0f;     // degrees, as slip_angle
    float angularSpeed = 0.0f;  // rad/s after the step
    float longitudinal = 0.0f;  // N of friction along the wheel, mean over the step, positive drives forwards
    float lateral = 0.0f;       // N of friction along the wheel's right, mean over the step
    Vec3 force;                 // N on the chassis, suspension and friction, world, mean over the step
    bool antiLock = false;      // antiLockSlip let off the brake in some sub-step
    bool traction = false;      // tractionSlip held the spin back in some sub-step
};

}  // namespace fa
