// Joint3D's sixDof type, the orientation motor of ball and sixDof joints, and what a joint reacts with: the force and
// torque of a whole step, and breaking over them. The other joint types are in physics3d_joints.cpp.
//
// A sixDof joint's axes are carried by the connected body (as in the reference pose): translations are measured along
// them like a slider's. Its rotations are the twist about Z (as a ball's) and the X and Y components of the rotation
// vector that swings the reference Z onto the present one, so each can be limited on its own.
#include <cmath>

#include "fa/core/det_math.h"
#include "joint_rows.h"

namespace fa::detail {

// The velocity a locked turning row asks for to close its error; none when correct_joints removes it (by_position).
static float turn_bias(float value, float rate, bool posed, float h) {
    return posed ? 0.0f : clamp(-kJointBeta / h * value, -kJointMaxBias, kJointMaxBias) * rate;
}

// Symmetric and positive: eliminated without pivoting.
void Physics3D::factor_rows(Rows6& r, const Body& A, const Body* B, Vec3 leverA, Vec3 leverB) {
    // Each row's turning on each body and what the inertia makes of it, once: a chain factors these many times a step.
    Vec3 wa[6] = {}, wb[6] = {}, ia[6] = {}, ib[6] = {};
    for (int i = 0; i < r.n; ++i) {
        wa[i] = cross(leverA, r.lin[i]) + r.ang[i];
        ia[i] = inv_inertia_mul(A, wa[i]);
        if (!B) continue;
        wb[i] = cross(leverB, r.lin[i]) + r.ang[i];
        ib[i] = inv_inertia_mul(*B, wb[i]);
    }
    for (int i = 0; i < r.n; ++i) {
        for (int k = 0; k < r.n; ++k) {
            float v = A.invMass * dot(r.lin[i], r.lin[k]) + dot(wa[i], ia[k]);
            if (B) v += B->invMass * dot(r.lin[i], r.lin[k]) + dot(wb[i], ib[k]);
            r.lu[i][k] = v;
        }
    }
    float diag[6] = {};
    for (int i = 0; i < r.n; ++i) diag[i] = r.lu[i][i];
    for (int c = 0; c < r.n; ++c) {
        // Relative (heavy bodies have tiny numbers) and just above float noise: a turning row behind an anchor far from
        // the centre keeps only (radius of gyration / distance) squared of its diagonal, and is still a row.
        r.used[c] = diag[c] > 0.0f && r.lu[c][c] > 5e-7f * diag[c];
        if (!r.used[c]) continue;
        for (int row = c + 1; row < r.n; ++row) {
            const float f = r.lu[row][c] / r.lu[c][c];
            for (int k = c + 1; k < r.n; ++k) r.lu[row][k] -= f * r.lu[c][k];
            r.lu[row][c] = f;
        }
    }
}

Physics3D::HeldRow Physics3D::hold_row(const Rows6& r, const Body& A, const Body* B, Vec3 leverA, Vec3 leverB, Vec3 lin,
                                       Vec3 ang) {
    // What one unit of impulse on the row does to the rate of the row of direction (l, a).
    const Vec3 wa = inv_inertia_mul(A, cross(leverA, lin) + ang);
    const Vec3 wb = B ? inv_inertia_mul(*B, cross(leverB, lin) + ang) : Vec3{};
    auto effect = [&](Vec3 l, Vec3 a) {
        float v = A.invMass * dot(l, lin) + dot(cross(leverA, l) + a, wa);
        if (B) v += B->invMass * dot(l, lin) + dot(cross(leverB, l) + a, wb);
        return v;
    };
    HeldRow out{lin, ang, {}, 0.0f};
    float u[6] = {};
    for (int i = 0; i < r.n; ++i) u[i] = effect(r.lin[i], r.ang[i]);
    r.solve(u, out.c);
    const float alone = effect(lin, ang);
    out.k = alone;
    for (int i = 0; i < r.n; ++i) {
        out.lin -= r.lin[i] * out.c[i];
        out.ang -= r.ang[i] * out.c[i];
        out.k -= out.c[i] * u[i];
    }
    if (!(out.k > 1e-5f * alone)) out = {{}, {}, {}, 0.0f};  // the block holds this direction already
    return out;
}

void Physics3D::Rows6::solve(const float* rhs, float* x) const {
    float y[6] = {};
    for (int i = 0; i < n; ++i) {
        y[i] = rhs[i];
        for (int k = 0; k < i; ++k)
            if (used[k]) y[i] -= lu[i][k] * y[k];
    }
    for (int i = n - 1; i >= 0; --i) {
        x[i] = 0.0f;
        if (!used[i]) continue;
        float v = y[i];
        for (int k = i + 1; k < n; ++k) v -= lu[i][k] * x[k];
        x[i] = v / lu[i][i];
    }
}

void Physics3D::read_sixdof(JointState& j, const Joint3D& jt) {
    j.dof = {};
    j.speedDriven = false;
    if (jt.type != JointType3D::SixDof) return;
    const JointMotion3D motions[6] = {jt.linearX, jt.linearY, jt.linearZ, jt.angularX, jt.angularY, jt.angularZ};
    for (int i = 0; i < 6; ++i) {
        const bool turn = i >= 3;
        const int c = i % 3;
        Dof& dof = j.dof[std::size_t(i)];
        dof.motion = motions[i];
        const float a = bounded_signed(turn ? jt.angularLower[c] : jt.linearLower[c], kJointMaxLength);
        const float b = bounded_signed(turn ? jt.angularUpper[c] : jt.linearUpper[c], kJointMaxLength);
        dof.lower = std::min(a, b);
        dof.upper = std::max(a, b);
        if (turn) {
            dof.lower = radians(clamp(dof.lower, -kJointMaxLimit, kJointMaxLimit));
            dof.upper = radians(clamp(dof.upper, -kJointMaxLimit, kJointMaxLimit));
        }
        const float speed = finite_or(turn ? jt.angularMotorSpeed[c] : jt.linearMotorSpeed[c], 0.0f);
        const float rest = finite_or(turn ? jt.angularSpringRest[c] : jt.linearSpringRest[c], 0.0f);
        dof.speed = bounded_signed(turn ? radians(speed) : speed, kJointMaxSpeed);
        // An angle a turn or more away is the same pose as its remainder.
        dof.rest = turn ? radians(std::fmod(rest, 360.0f)) : bounded_signed(rest, kJointMaxLength);
        dof.maxForce = bounded(turn ? jt.angularMotorTorque[c] : jt.linearMotorForce[c], kJointMaxForce);
        dof.hertz = bounded_hertz(turn ? jt.angularSpringHertz[c] : jt.linearSpringHertz[c]);
        dof.ratio = bounded(turn ? jt.angularSpringDamping[c] : jt.linearSpringDamping[c], kJointMaxRatio);
        if (dof.motion != JointMotion3D::Locked && dof.maxForce > 0.0f && dof.speed != 0.0f) j.speedDriven = true;
    }
    // Which turn is measured as a twist (the other two as the swing of its axis): about Z, or about X or Y when the
    // joint turns about that one alone. A swing is only an angle within half a turn, so a wheel about X would be lost.
    const bool x = motions[3] != JointMotion3D::Locked, y = motions[4] != JointMotion3D::Locked,
               z = motions[5] != JointMotion3D::Locked;
    const int about = x && !y && !z ? 0 : (y && !x && !z ? 1 : 2);
    if (about != j.twistAxis) j.angle = 0.0f;  // the count was of the turn about another axis
    j.twistAxis = about;
}

// The joint's axes in this body's frame: Z = axis, X = what of swingAxis is across it (by default the one that makes
// the three the entity's own X, Y, Z when axis is Z), Y = Z x X.
void Physics3D::build_sixdof_frame(JointState& j, const Joint3D& jt) {
    const Vec3 z = j.axisA;
    const Vec3 swing = finite_vec(jt.swingAxis);
    Vec3 x = swing - z * dot(swing, z);
    if (!(length_sq(x) > 1e-8f)) x = cross(Vec3{0, 1, 0}, z);
    if (!(length_sq(x) > 1e-8f)) x = Vec3{1, 0, 0} - z * z.x;
    j.frame[0] = normalize(x);
    j.frame[1] = cross(z, j.frame[0]);
    j.frame[2] = z;
}

// The three turning rows at the present pose: where each angle is, and its Jacobian.
void Physics3D::sixdof_angles(JointState& j, const Body& A, const Vec3* RB, DofRow* turns) {
    const int k = j.twistAxis;
    const int kx = (k + 1) % 3, ky = (k + 2) % 3;  // for Z these are X and Y
    const Vec3 ref[3] = {frame_to_world(RB, j.refAxis[kx]), frame_to_world(RB, j.refAxis[ky]),
                         frame_to_world(RB, j.refAxis[k])};
    const Vec3 now = frame_to_world(A.rot, j.frame[k]);
    // The swing: the rotation vector (x, y) that takes the reference Z onto the present one, and how fast each of its
    // two components changes with the relative angular velocity.
    const Vec3 dc{dot(now, ref[0]), dot(now, ref[1]), dot(now, ref[2])};
    const float sinT = std::sqrt(dc.x * dc.x + dc.y * dc.y);
    const float theta = det::atan2(sinT, dc.z);
    float g = 1.0f + theta * theta / 6.0f, dg = -1.0f / 3.0f;  // theta / sin(theta) and its slope over cos(theta)
    if (sinT > 1e-3f || dc.z < 0.0f) {
        // Floored only past a quarter turn (near half a turn the rows below take over). A small swing divides by its own
        // sine: floored, its angle and Jacobian came out short and changed size from step to step, and the warm-started
        // impulse overshot by up to as much.
        const float s = dc.z < 0.0f ? std::max(sinT, 0.02f) : sinT;
        g = theta / s;
        dg = (dc.z * g - 1.0f) / (s * s);
    }
    DofRow& swingX = turns[kx];
    DofRow& swingY = turns[ky];
    swingX.value = -dc.y * g;
    swingX.dir = ref[0] * (dc.z * g - dc.y * dc.y * dg) + ref[1] * (dc.x * dc.y * dg) - ref[2] * (dc.x * g);
    swingY.value = dc.x * g;
    swingY.dir = ref[0] * (dc.x * dc.y * dg) + ref[1] * (dc.z * g - dc.x * dc.x * dg) - ref[2] * (dc.y * g);
    swingX.rate = swingY.rate = 1.0f;
    if (dc.z < 0.0f && sinT < 0.02f) {  // swung (all but) half a turn: the formulas above lose it, at 180 degrees to 0
        const float ux = sinT > 1e-6f ? -dc.y / sinT : 1.0f, uy = sinT > 1e-6f ? dc.x / sinT : 0.0f;
        swingX.value = ux * theta;
        swingY.value = uy * theta;
        swingX.dir = ref[0];
        swingY.dir = ref[1];
    }
    j.angle =
        twist_angle(j.rest, A.rot, RB, j.frame[k], j.angle, j.dof[std::size_t(3 + k)].motion == JointMotion3D::Free);
    DofRow& twist = turns[k];
    const Vec3 sum = ref[2] + now;
    const float len = length(sum);
    twist.value = j.angle;
    twist.dir = len > 1e-3f ? sum / len : Vec3{};  // swung half a turn: there is no twist to hold
    twist.rate = len > 1e-3f ? 0.5f * len : 1.0f;  // cos(swing / 2)
}

void Physics3D::prepare_sixdof(JointState& j, const Body& A, const Body* B, float h) {
    const Vec3* RB = B ? B->rot : kIdentityAxes;
    const bool posed = by_position(A, B);
    const float im = A.invMass + (B ? B->invMass : 0.0f);
    Vec3 ref[3];  // the joint's axes as in the reference pose, carried by B
    for (int i = 0; i < 3; ++i) ref[i] = B ? frame_to_world(RB, j.refAxis[i]) : j.refAxis[i];
    const Vec3 d = A.center + j.rA - (B ? B->center + j.rB : j.anchorB);
    j.s = j.rB + d;  // B's lever to where A is

    auto lin_k = [&](Vec3 u, Vec3 v) {
        float k = im * dot(u, v) + dot(cross(j.rA, u), inv_inertia_mul(A, cross(j.rA, v)));
        if (B) k += dot(cross(j.s, u), inv_inertia_mul(*B, cross(j.s, v)));
        return k;
    };
    auto ang_k = [&](Vec3 t) {
        float k = dot(t, inv_inertia_mul(A, t));
        if (B) k += dot(t, inv_inertia_mul(*B, t));
        return k;
    };

    j.pBias = {};
    for (int i = 0; i < 3; ++i) {
        DofRow& row = j.row[std::size_t(i)];
        row.dir = ref[i];
        row.value = dot(d, ref[i]);
        row.rate = 1.0f;
        row.k = std::max(lin_k(ref[i], ref[i]), 1e-9f);
        j.position[i] = row.value;
        if (j.dof[std::size_t(i)].motion == JointMotion3D::Locked && !posed)  // else: correct_joints
            j.pBias[i] = clamp(-kJointBeta / h * row.value, -kJointMaxBias, kJointMaxBias);
    }

    sixdof_angles(j, A, RB, &j.row[3]);
    for (int i = 3; i < 6; ++i) {
        DofRow& row = j.row[std::size_t(i)];
        const float k = ang_k(row.dir);
        row.k = length_sq(row.dir) > 1e-6f && k > 0.0f ? k : 0.0f;  // 0 = no row
    }
    for (int i = 0; i < 6; ++i) {
        const Dof& dof = j.dof[std::size_t(i)];
        if (dof.hertz > 0.0f) j.row[std::size_t(i)].soft = make_soft(dof.hertz, dof.ratio, h);
    }
    // Every locked axis, translations and rotations, is solved as one block: one by one they converge too slowly for a
    // body held far from its centre of mass, and it swung ever harder.
    j.lock.n = 0;
    for (int i = 0; i < 6; ++i) {
        const DofRow& row = j.row[std::size_t(i)];
        if (j.dof[std::size_t(i)].motion != JointMotion3D::Locked || !(row.k > 0.0f)) continue;
        j.lockAxis[j.lock.n] = i;
        j.lock.add(i < 3 ? row.dir : Vec3{}, i < 3 ? Vec3{} : row.dir);
    }
    factor_rows(j.lock, A, B, j.rA, j.s);
    for (int i = 0; i < 6; ++i) {
        const DofRow& row = j.row[std::size_t(i)];
        j.held[i] = {{}, {}, {}, 0.0f};
        if (j.dof[std::size_t(i)].motion != JointMotion3D::Locked && row.k > 0.0f)
            j.held[i] = hold_row(j.lock, A, B, j.rA, j.s, i < 3 ? row.dir : Vec3{}, i < 3 ? Vec3{} : row.dir);
    }
}

// Warm start, of the rows the settings have now only.
void Physics3D::warm_sixdof(JointState& j, Body& A, Body* B) {
    Vec3 P{}, L = j.driveImp;
    for (int i = 0; i < 6; ++i) {
        const Dof& dof = j.dof[std::size_t(i)];
        const DofRow& row = j.row[std::size_t(i)];
        DofImpulse& imp = j.dofImp[std::size_t(i)];
        const bool locked = dof.motion == JointMotion3D::Locked;
        if (!locked) imp.lock = 0.0f;
        if (dof.motion != JointMotion3D::Limited) imp.low = imp.up = 0.0f;
        if (locked || !(dof.maxForce > 0.0f)) imp.motor = 0.0f;
        if (locked || !(dof.hertz > 0.0f)) imp.spring = 0.0f;
        if (!(row.k > 0.0f)) imp = {};
        (i < 3 ? P : L) += row.dir * imp.total();
    }
    push_pair(j, A, B, P);
    push_ang(A, L);
    if (B) push_ang(*B, -L);
}

void Physics3D::solve_sixdof(JointState& j, Body& A, Body* B, float h) {
    if (j.driveOn) solve_drive(j, A, B, h);  // before the locks and limits, which win over it
    for (const int i : {3, 4, 5, 0, 1, 2}) {
        const Dof& dof = j.dof[std::size_t(i)];
        const DofRow& row = j.row[std::size_t(i)];
        DofImpulse& imp = j.dofImp[std::size_t(i)];
        const HeldRow& held = j.held[i];
        if (!(held.k > 0.0f)) continue;  // locked (solved together, below) or no row
        const bool turn = i >= 3;
        const bool posed = by_position(A, B);
        auto along = [&](float L) { push_held(j, A, B, j.s, held, L); };
        auto rate = [&]() {
            if (turn) return dot((A.angVel - (B ? B->angVel : Vec3{})) * kDegToRad, row.dir);
            return dot(joint_velocity(j, A, B), row.dir);
        };
        if (dof.hertz > 0.0f) {
            float off = row.value - dof.rest;
            if (i == 3 + j.twistAxis && dof.motion == JointMotion3D::Free) off = wrap_pi(off);  // the shorter way round
            const float pull = bounded_signed(row.soft.biasRate * off * row.rate, kJointMaxSpeed);
            const float L = -row.soft.massScale / held.k * (rate() + pull) - row.soft.impulseScale * imp.spring;
            imp.spring += L;
            along(L);
        }
        if (dof.maxForce > 0.0f)
            solve_motor_row(imp.motor, dof.speed * row.rate, rate(), held.k, dof.maxForce * h, along);
        if (dof.motion != JointMotion3D::Limited) continue;
        if (turn) {
            solve_lower_row(imp.low, -limit_bound(row.value - dof.lower, h, posed) * row.rate, rate(), held.k, along);
            solve_upper_row(imp.up, limit_bound(dof.upper - row.value, h, posed) * row.rate, rate(), held.k, along);
        } else {
            solve_length_limits(j, A, B, h, row.dir, held, row.value, dof.lower, dof.upper, imp.low, imp.up);
        }
    }
    // The locked axes last: they win.
    if (j.lock.n == 0) return;
    const bool posed = by_position(A, B);
    const Vec3 v = joint_velocity(j, A, B);
    const Vec3 w = (A.angVel - (B ? B->angVel : Vec3{})) * kDegToRad;
    float rhs[6] = {}, x[6] = {};
    for (int r = 0; r < j.lock.n; ++r) {
        const int i = j.lockAxis[r];
        const DofRow& row = j.row[std::size_t(i)];
        rhs[r] = i < 3 ? j.pBias[i] - dot(v, row.dir) : turn_bias(row.value, row.rate, posed, h) - dot(w, row.dir);
    }
    j.lock.solve(rhs, x);
    Vec3 P{}, L{};
    for (int r = 0; r < j.lock.n; ++r) {
        j.dofImp[std::size_t(j.lockAxis[r])].lock += x[r];
        P += j.lock.lin[r] * x[r];
        L += j.lock.ang[r] * x[r];
    }
    push_pair(j, A, B, P);
    push_ang(A, L);
    if (B) push_ang(*B, -L);
}

// The orientation motor: a soft constraint on the whole rotation from targetRotation, solved as one 3x3 block (stable for
// any stiffness, whatever the two inertias), with at most maxMotorTorque.
void Physics3D::prepare_drive(JointState& j, const Body& A, const Body* B, float h) {
    const Vec3* RB = B ? B->rot : kIdentityAxes;
    Quat q = relative_rotation(A.rot, RB) * (j.rest * j.target).conjugate();  // what it is past the target, in B
    if (q.w < 0.0f) q = {-q.x, -q.y, -q.z, -q.w};
    const Vec3 v{q.x, q.y, q.z};
    const float s = length(v);
    const Vec3 error = s > 1e-6f ? v * (2.0f * det::atan2(s, q.w) / s) : v * 2.0f;
    j.driveError = B ? frame_to_world(RB, error) : error;
    auto kmul = [&](Vec3 u) {
        Vec3 r = inv_inertia_mul(A, u);
        if (B) r += inv_inertia_mul(*B, u);
        return r;
    };
    if (j.type == JointType3D::Hinge) {  // one row, about the axis: the rest of the turning is the hinge's own
        const Vec3 a = frame_to_world(A.rot, j.axisA);
        const float k = dot(a, kmul(a));
        j.driveError = a * dot(j.driveError, a);
        for (int i = 0; i < 3; ++i) j.driveKinv[i] = k > 1e-9f ? a * (a[i] / k) : Vec3{};
        j.driveImp = a * dot(j.driveImp, a);
        j.driveSoft = make_soft(j.motorHertz, j.motorRatio, h);
        return;
    }
    const Vec3 c0 = kmul({1, 0, 0}), c1 = kmul({0, 1, 0}), c2 = kmul({0, 0, 1});
    const float det = dot(c0, cross(c1, c2));
    if (solvable(c0, c1, c2, det)) {
        j.driveKinv[0] = cross(c1, c2) / det;
        j.driveKinv[1] = cross(c2, c0) / det;
        j.driveKinv[2] = cross(c0, c1) / det;
    } else {
        j.driveKinv[0] = j.driveKinv[1] = j.driveKinv[2] = {};
    }
    j.driveSoft = make_soft(j.motorHertz, j.motorRatio, h);
}

void Physics3D::solve_drive(JointState& j, Body& A, Body* B, float h) {
    const Vec3 w = (A.angVel - (B ? B->angVel : Vec3{})) * kDegToRad;
    const Vec3 v = w + j.driveError * j.driveSoft.biasRate;
    const Vec3 kv{dot(j.driveKinv[0], v), dot(j.driveKinv[1], v), dot(j.driveKinv[2], v)};
    Vec3 next = j.driveImp - kv * j.driveSoft.massScale - j.driveImp * j.driveSoft.impulseScale;
    const float size = length(next), cap = j.maxTorque * h;
    if (size > cap) next = next * (cap / size);
    const Vec3 L = next - j.driveImp;
    j.driveImp = next;
    push_ang(A, L);
    if (B) push_ang(*B, -L);
}

// The impulse (linear and angular, on A) that brings the two bodies from rest to the velocity the joint's rows ask for to
// pull drifted anchors and axes back (their Baumgarte targets). The solver works after the motion, so a loaded joint
// carries that velocity from one sub-step to the next: building it up (a joint just made or woken) is not load, and left
// in the reaction it read about 15 % high in that step.
void Physics3D::correction_impulse(const JointState& j, const Body& A, const Body* B, float h, Vec3& P, Vec3& L) {
    Rows6 rows;
    float target[6] = {};
    const bool posed = by_position(A, B);
    auto linear = [&](Vec3 dir, float b) {
        if (rows.n < 6) target[rows.n] = b;
        rows.add(dir, {});
    };
    auto angular = [&](Vec3 dir, float b) {
        if (rows.n < 6) target[rows.n] = b;
        rows.add({}, dir);
    };
    // A limit that pushes is one row, whichever of its two sides does (they push along the same direction); its target
    // is a correction only when it is past the limit.
    auto past = [&](float value, float lower, float upper) {
        if (value < lower) return -limit_bound(value - lower, h, posed);
        return upper < value ? limit_bound(upper - value, h, posed) : 0.0f;
    };
    auto length_limits = [&](Vec3 dir, float value, float lower, float upper, float lowImp, float upImp) {
        if (lowImp != 0.0f || upImp != 0.0f) linear(dir, past(value, lower, upper));
    };
    auto angle_limits = [&](Vec3 dir, float rate, float value, float lower, float upper, float lowImp, float upImp) {
        if (lowImp != 0.0f || upImp != 0.0f) angular(dir, past(value, lower, upper) * rate);
    };
    const bool point = j.type == JointType3D::Hinge || j.type == JointType3D::Ball || j.type == JointType3D::Fixed;
    const float gain = kJointBeta / h;
    if (point)
        for (int i = 0; i < 3; ++i) linear(kIdentityAxes[i], -j.pBias[i]);  // its bias is B's velocity past A's
    if (j.type == JointType3D::Fixed || j.type == JointType3D::Slider)
        for (int i = 0; i < 3; ++i) angular(kIdentityAxes[i], gain * j.fixBias[i]);
    switch (j.type) {
        case JointType3D::Hinge:
            angular(j.t1, gain * dot(j.fixBias, j.t1));
            angular(j.t2, gain * dot(j.fixBias, j.t2));
            if (j.useLimits) angle_limits(j.aw, 1.0f, j.angle, j.lower, j.upper, j.lowImp, j.upImp);
            break;
        case JointType3D::Ball:
            if (j.twistOn)
                angle_limits(j.twistU, j.twistCos, j.angle, j.twistLower, j.twistUpper, j.twistLowImp, j.twistUpImp);
            if (j.swingOn && j.swingImp != 0.0f)
                angular(j.swingJ, j.swingGap < 0.0f ? limit_bound(j.swingGap, h, posed) : 0.0f);
            break;
        case JointType3D::Fixed: break;
        case JointType3D::Slider:
            linear(j.t1, dot(j.pBias, j.t1));
            linear(j.t2, dot(j.pBias, j.t2));
            if (j.useLimits) length_limits(j.n, j.translation, j.lower, j.upper, j.lowImp, j.upImp);
            break;
        case JointType3D::Distance:
            if (!j.spring && !j.useLimits) linear(j.n, j.pBias.x);
            if (j.useLimits) length_limits(j.n, j.translation, j.lower, j.upper, j.lowImp, j.upImp);
            break;
        case JointType3D::SixDof:
            for (int i = 0; i < 6; ++i) {
                const Dof& dof = j.dof[std::size_t(i)];
                const DofRow& row = j.row[std::size_t(i)];
                const DofImpulse& imp = j.dofImp[std::size_t(i)];
                if (!(row.k > 0.0f)) continue;
                if (dof.motion == JointMotion3D::Locked) {
                    if (i < 3)
                        linear(row.dir, j.pBias[i]);
                    else
                        angular(row.dir, turn_bias(row.value, row.rate, posed, h));
                } else if (dof.motion == JointMotion3D::Limited) {
                    if (i < 3)
                        length_limits(row.dir, row.value, dof.lower, dof.upper, imp.low, imp.up);
                    else
                        angle_limits(row.dir, row.rate, row.value, dof.lower, dof.upper, imp.low, imp.up);
                }
            }
            break;
    }
    P = L = {};
    bool any = false;
    for (int i = 0; i < rows.n; ++i) any = any || target[i] != 0.0f;
    if (!any) return;
    float x[6] = {};
    factor_rows(rows, A, B, j.rA, point ? j.rB : j.s);
    rows.solve(target, x);
    for (int i = 0; i < rows.n; ++i) {
        P += rows.lin[i] * x[i];
        L += rows.ang[i] * x[i];
    }
}

// The correction a loaded joint was pulling with when its scene was saved. It is not saved, but the velocities are: a
// joint solved on its own leaves along its locked directions exactly the velocity its correction asked for.
void Physics3D::carried_from_velocity(JointState& j, const Body& A, const Body* B) {
    const Vec3* RB = B ? B->rot : kIdentityAxes;
    const bool point = j.type == JointType3D::Hinge || j.type == JointType3D::Ball || j.type == JointType3D::Fixed;
    const Vec3 rA = frame_to_world(A.rot, j.anchorA);
    const Vec3 rB = B ? frame_to_world(RB, j.anchorB) : Vec3{};
    const Vec3 d = A.center + rA - (B ? B->center + rB : j.anchorB);
    const Vec3 leverB = point ? rB : rB + d;
    const Vec3 v =
        A.vel + cross(A.angVel * kDegToRad, rA) - (B ? B->vel + cross(B->angVel * kDegToRad, leverB) : Vec3{});
    const Vec3 w = (A.angVel - (B ? B->angVel : Vec3{})) * kDegToRad;
    Rows6 rows;
    float target[6] = {};
    auto linear = [&](Vec3 dir) {
        if (rows.n < 6) target[rows.n] = dot(v, dir);
        rows.add(dir, {});
    };
    auto angular = [&](Vec3 dir) {
        if (rows.n < 6) target[rows.n] = dot(w, dir);
        rows.add({}, dir);
    };
    const Vec3 axis = normalize(frame_to_world(A.rot, j.axisA));
    const Vec3 t1 = normalize(cross(axis, std::fabs(axis.x) < 0.7f ? Vec3{1, 0, 0} : Vec3{0, 1, 0}));
    const Vec3 t2 = cross(axis, t1);
    if (point)
        for (int i = 0; i < 3; ++i) linear(kIdentityAxes[i]);
    if (j.type == JointType3D::Fixed || j.type == JointType3D::Slider)
        for (int i = 0; i < 3; ++i) angular(kIdentityAxes[i]);
    if (j.type == JointType3D::Hinge) {
        angular(t1);
        angular(t2);
    } else if (j.type == JointType3D::Slider) {
        linear(t1);
        linear(t2);
    } else if (j.type == JointType3D::Distance && !j.spring && !j.useLimits && length_sq(d) > 1e-12f) {
        linear(normalize(d));
    } else if (j.type == JointType3D::SixDof) {
        DofRow turns[3];
        sixdof_angles(j, A, RB, turns);
        for (int i = 0; i < 6; ++i) {
            if (j.dof[std::size_t(i)].motion != JointMotion3D::Locked) continue;
            if (i < 3)
                linear(B ? frame_to_world(RB, j.refAxis[i]) : j.refAxis[i]);
            else if (length_sq(turns[i - 3].dir) > 1e-6f)
                angular(turns[i - 3].dir);
        }
    }
    float x[6] = {};
    factor_rows(rows, A, B, rA, leverB);
    rows.solve(target, x);
    j.carriedP = j.carriedL = {};
    for (int i = 0; i < rows.n; ++i) {
        j.carriedP += rows.lin[i] * x[i];
        j.carriedL += rows.ang[i] * x[i];
    }
}

// The accumulated impulses at the end of a sub-step are all the joint did in it (the warm start applied the old ones).
void Physics3D::measure_joints(float h, bool first, bool last) {
    for (JointState* jp : jointOrder_) {
        JointState& j = *jp;
        if (!j.active || !j.live) continue;
        Vec3 P{}, L{};  // linear and angular, on this body
        switch (j.type) {
            case JointType3D::Hinge:
                P = -j.pImp;
                L = j.aImp + j.aw * (j.lowImp + j.upImp + j.motorImp) + j.driveImp;
                break;
            case JointType3D::Ball:
                P = -j.pImp;
                L = j.swingJ * j.swingImp + j.twistU * (j.twistLowImp + j.twistUpImp) + j.driveImp;
                break;
            case JointType3D::Fixed:
                P = -j.pImp;
                L = j.aImp;
                break;
            case JointType3D::Slider:
                P = j.pImp + j.n * (j.lowImp + j.upImp + j.motorImp);
                L = j.aImp;
                break;
            case JointType3D::Distance: P = j.n * (j.rodImp + j.springImp + j.lowImp + j.upImp); break;
            case JointType3D::SixDof:
                L = j.driveImp;
                for (int i = 0; i < 6; ++i)
                    (i < 3 ? P : L) += j.row[std::size_t(i)].dir * j.dofImp[std::size_t(i)].total();
                break;
        }
        j.sumP += P;
        j.sumL += L + j.dampImp;
        const Body& A = bodies_[j.ia];
        const Body* B = j.hasB ? &bodies_[j.ib] : nullptr;
        // A joint jointed to another dynamic body corrects positions, never velocities: there is nothing to carry.
        if (first && j.fresh && by_position(A, B)) j.carriedP = j.carriedL = {};
        j.fresh = false;
        // Only what the step ends with is asked for (finish_reaction).
        if (last) correction_impulse(j, A, B, h, j.corrP, j.corrL);
        j.measured = true;
    }
}

// The force and torque of the step that has ended, and whether the joint held them.
void Physics3D::finish_reaction(World& world, JointState& j, Joint3D& jt, float dt) {
    const float per = dt > 0.0f ? 1.0f / dt : 0.0f;
    jt.reactionForce = (j.sumP - (j.corrP - j.carriedP)) * per;
    jt.reactionTorque = (j.sumL - (j.corrL - j.carriedL)) * per;
    j.carriedP = j.corrP;
    j.carriedL = j.corrL;
    // Just made or loaded: the solver has not found its load yet, and what it takes meanwhile can be far above it.
    // Counted in steps of the simulation; half a step keeps the rounding of the subtraction out of the count.
    if (j.settling > 0.5f * dt) {
        j.settling -= dt;
        return;
    }
    const float force = length(jt.reactionForce), torque = length(jt.reactionTorque);
    if (!(j.breakForce > 0.0f && force > j.breakForce) && !(j.breakTorque > 0.0f && torque > j.breakTorque)) return;
    jt.broken = true;
    jt.reactionForce = jt.reactionTorque = {};
    j.broken = true;
    j.built = false;
    j.active = false;
    wake(bodies_[j.ia]);
    if (j.hasB) wake(bodies_[j.ib]);
    auto rounded = [](float v) { return std::round(double(v) * 100.0) / 100.0; };
    Json data = {{"id", world.id_of(j.e)},
                 {"connected", j.conn.is_null() ? std::string() : world.id_of(j.conn)},
                 {"force", rounded(force)},
                 {"torque", rounded(torque)}};
    world.events().game.push_back(GameEvent{"joint.broken", std::move(data), j.e});
}

}  // namespace fa::detail
