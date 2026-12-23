// The one-dimensional constraint rows every 3D joint type is made of (physics3d_joints.cpp, physics3d_sixdof.cpp).
// A row has an effective mass 1 / k, the rate of what it constrains and an accumulated impulse; `apply` gives the change
// of the impulse to the two bodies.
#pragma once

#include <algorithm>
#include <cmath>

#include "physics_internal.h"

namespace fa::detail {

constexpr float kJointBeta = 0.2f;        // fraction of a position error removed per sub-step
constexpr float kJointMaxBias = 10.0f;    // fastest correction of a position error (m/s, rad/s)
constexpr float kJointMaxLimit = 179.0f;  // degrees: the widest swing or twist limit that is not "free" (180)

inline float finite_or(float v, float fallback) { return std::isfinite(v) ? v : fallback; }
// What a joint is made of, with 0 for a number that is not finite: a NaN would make NaN velocities, and compares
// different from itself, which would rebuild the joint every step and keep its bodies awake.
inline Vec3 finite_vec(Vec3 v) { return {finite_or(v.x, 0.0f), finite_or(v.y, 0.0f), finite_or(v.z, 0.0f)}; }

// How fast a one-sided row may approach (err > 0, still inside the limit) or must return (err < 0). The position error of
// a chain is removed by correct_joints, so its rows only stop the motion.
inline float limit_bound(float err, float h, bool chain) {
    if (err > 0.0f) return err / h;
    return chain ? 0.0f : std::max(kJointBeta * err / h, -kJointMaxBias);
}

// A joint of a chain (three or more jointed dynamic bodies, see kChainIterations): its anchors are brought together by
// moving the bodies, not through the velocity.
template <class B>
bool in_chain(const B& a, const B* b) {
    return a.chainDrag > 0.0f || (b && b->chainDrag > 0.0f);
}

inline float wrap_pi(float a) {
    a = std::fmod(a + kPi, kTau);
    if (a < 0.0f) a += kTau;
    return a - kPi;
}

// Can a point constraint's matrix (columns c0, c1, c2) be inverted? Relative to its own size, which is about 1 / mass on
// the diagonal: an absolute limit let go of every body over some ten tonnes.
inline bool solvable(Vec3 c0, Vec3 c1, Vec3 c2, float det) { return std::fabs(det) > 1e-9f * c0.x * c1.y * c2.z; }

// The rotation of A in B's frame (B = the world when there is none).
inline Quat relative_rotation(const Vec3* RA, const Vec3* RB) {
    const Vec3 c[3] = {world_to_frame(RB, RA[0]), world_to_frame(RB, RA[1]), world_to_frame(RB, RA[2])};
    return quat_of(c);
}

// The twist of A about its axis since the reference pose (swing-twist decomposition): continuous, so a limit near half a
// turn holds. With no limit on either side (`free`) it stays in (-pi, pi], or a limit set later would unwind every turn
// made before.
inline float twist_angle(Quat ref, const Vec3* RA, const Vec3* RB, Vec3 axisA, float previous, bool free) {
    Quat q = ref.conjugate() * relative_rotation(RA, RB);
    if (q.w < 0.0f) q = {-q.x, -q.y, -q.z, -q.w};
    const float s = dot(Vec3{q.x, q.y, q.z}, axisA);
    if (s * s + q.w * q.w < 1e-6f) return previous;  // swung half a turn: the twist is undefined there
    const float twist = 2.0f * det::atan2(s, q.w);
    if (free) return -wrap_pi(-twist);
    return previous + wrap_pi(twist - previous);
}

// A lower limit: the impulse only pushes towards more (accumulated >= 0). `bound` is the lowest rate allowed.
template <class Apply>
void solve_lower_row(float& acc, float bound, float rate, float k, Apply&& apply) {
    const float L = (bound - rate) / k;
    const float next = std::max(acc + L, 0.0f);
    apply(next - acc);
    acc = next;
}
// An upper limit (accumulated <= 0). `bound` is the highest rate allowed.
template <class Apply>
void solve_upper_row(float& acc, float bound, float rate, float k, Apply&& apply) {
    const float L = (bound - rate) / k;
    const float next = std::min(acc + L, 0.0f);
    apply(next - acc);
    acc = next;
}
// A motor: drives the rate to `target` with at most `cap` of impulse either way.
template <class Apply>
void solve_motor_row(float& acc, float target, float rate, float k, float cap, Apply&& apply) {
    const float L = (target - rate) / k;
    const float next = clamp(acc + L, -cap, cap);
    apply(next - acc);
    acc = next;
}

}  // namespace fa::detail
