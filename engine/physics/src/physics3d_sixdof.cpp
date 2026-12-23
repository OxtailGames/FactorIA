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
        const float a = finite_or(turn ? jt.angularLower[c] : jt.linearLower[c], 0.0f);
        const float b = finite_or(turn ? jt.angularUpper[c] : jt.linearUpper[c], 0.0f);
        dof.lower = std::min(a, b);
        dof.upper = std::max(a, b);
        if (turn) {
            dof.lower = radians(clamp(dof.lower, -kJointMaxLimit, kJointMaxLimit));
            dof.upper = radians(clamp(dof.upper, -kJointMaxLimit, kJointMaxLimit));
        }
        const float speed = finite_or(turn ? jt.angularMotorSpeed[c] : jt.linearMotorSpeed[c], 0.0f);
        const float rest = finite_or(turn ? jt.angularSpringRest[c] : jt.linearSpringRest[c], 0.0f);
        dof.speed = turn ? radians(speed) : speed;
        dof.rest = turn ? radians(rest) : rest;
        dof.maxForce = std::max(finite_or(turn ? jt.angularMotorTorque[c] : jt.linearMotorForce[c], 0.0f), 0.0f);
        dof.hertz = std::max(finite_or(turn ? jt.angularSpringHertz[c] : jt.linearSpringHertz[c], 0.0f), 0.0f);
        dof.ratio = std::max(finite_or(turn ? jt.angularSpringDamping[c] : jt.linearSpringDamping[c], 0.0f), 0.0f);
        if (dof.motion != JointMotion3D::Locked && dof.maxForce > 0.0f && dof.speed != 0.0f) j.speedDriven = true;
    }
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

void Physics3D::prepare_sixdof(JointState& j, const Body& A, const Body* B, float h) {
    const Vec3* RB = B ? B->rot : kIdentityAxes;
    const bool chain = in_chain(A, B);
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

    // The locked translations are solved together: the others are 1 on the diagonal, apart from the rest.
    Vec3 c[3];
    j.pBias = {};
    for (int i = 0; i < 3; ++i) {
        const bool locked = j.dof[std::size_t(i)].motion == JointMotion3D::Locked;
        DofRow& row = j.row[std::size_t(i)];
        row.dir = ref[i];
        row.value = dot(d, ref[i]);
        row.rate = 1.0f;
        row.k = std::max(lin_k(ref[i], ref[i]), 1e-9f);
        j.position[i] = row.value;
        for (int a = 0; a < 3; ++a) {
            const bool both = locked && j.dof[std::size_t(a)].motion == JointMotion3D::Locked;
            c[i][a] = both ? lin_k(ref[a], ref[i]) : (a == i ? 1.0f : 0.0f);
        }
        if (locked && !chain)  // a chain's error is removed by correct_joints
            j.pBias[i] = clamp(-kJointBeta / h * row.value, -kJointMaxBias, kJointMaxBias);
    }
    const float det = dot(c[0], cross(c[1], c[2]));
    if (solvable(c[0], c[1], c[2], det)) {
        j.kinv[0] = cross(c[1], c[2]) / det;
        j.kinv[1] = cross(c[2], c[0]) / det;
        j.kinv[2] = cross(c[0], c[1]) / det;
    } else {
        j.kinv[0] = j.kinv[1] = j.kinv[2] = {};
    }

    // The swing: the rotation vector (x, y) that takes the reference Z onto the present one, and how fast each of its
    // two components changes with the relative angular velocity.
    j.angle = twist_angle(j.rest, A.rot, RB, j.axisA, j.angle, j.dof[5].motion == JointMotion3D::Free);
    const Vec3 now = j.aw;
    const Vec3 dc{dot(now, ref[0]), dot(now, ref[1]), dot(now, ref[2])};
    const float sinT = std::sqrt(dc.x * dc.x + dc.y * dc.y);
    const float theta = det::atan2(sinT, dc.z);
    float g = 1.0f + theta * theta / 6.0f, dg = -1.0f / 3.0f;  // theta / sin(theta) and its slope over cos(theta)
    if (sinT > 1e-3f || dc.z < 0.0f) {
        const float s = std::max(sinT, 0.02f);
        g = theta / s;
        dg = (dc.z * g - 1.0f) / (s * s);
    }
    DofRow& swingX = j.row[3];
    DofRow& swingY = j.row[4];
    swingX.value = -dc.y * g;
    swingX.dir = ref[0] * (dc.z * g - dc.y * dc.y * dg) + ref[1] * (dc.x * dc.y * dg) - ref[2] * (dc.x * g);
    swingY.value = dc.x * g;
    swingY.dir = ref[0] * (dc.x * dc.y * dg) + ref[1] * (dc.z * g - dc.x * dc.x * dg) - ref[2] * (dc.y * g);
    swingX.rate = swingY.rate = 1.0f;
    DofRow& twist = j.row[5];
    const Vec3 sum = ref[2] + now;
    const float len = length(sum);
    twist.value = j.angle;
    twist.dir = len > 1e-3f ? sum / len : Vec3{};  // swung half a turn: there is no twist to hold
    twist.rate = len > 1e-3f ? 0.5f * len : 1.0f;  // cos(swing / 2)
    for (int i = 3; i < 6; ++i) {
        DofRow& row = j.row[std::size_t(i)];
        const float k = ang_k(row.dir);
        row.k = length_sq(row.dir) > 1e-6f && k > 0.0f ? k : 0.0f;  // 0 = no row
    }
    for (int i = 0; i < 6; ++i) {
        const Dof& dof = j.dof[std::size_t(i)];
        if (dof.hertz > 0.0f) j.row[std::size_t(i)].soft = make_soft(dof.hertz, dof.ratio, h);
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
    // The rotations first, then the translations.
    for (const int i : {3, 4, 5, 0, 1, 2}) {
        const Dof& dof = j.dof[std::size_t(i)];
        const DofRow& row = j.row[std::size_t(i)];
        DofImpulse& imp = j.dofImp[std::size_t(i)];
        if (!(row.k > 0.0f)) continue;
        const bool turn = i >= 3;
        auto along = [&](float L) {
            if (turn) {
                push_ang(A, row.dir * L);
                if (B) push_ang(*B, row.dir * -L);
            } else {
                push_pair(j, A, B, row.dir * L);
            }
        };
        auto rate = [&]() {
            if (turn) return dot((A.angVel - (B ? B->angVel : Vec3{})) * kDegToRad, row.dir);
            return dot(joint_velocity(j, A, B), row.dir);
        };
        if (dof.motion == JointMotion3D::Locked) {
            if (!turn) continue;  // together, below
            const float target = clamp(-kJointBeta / h * row.value, -kJointMaxBias, kJointMaxBias) * row.rate;
            const float L = (target - rate()) / row.k;
            imp.lock += L;
            along(L);
            continue;
        }
        if (dof.hertz > 0.0f) {
            float off = row.value - dof.rest;
            if (i == 5 && dof.motion == JointMotion3D::Free) off = wrap_pi(off);  // the shorter way round
            const float L = -row.soft.massScale / row.k * (rate() + row.soft.biasRate * off * row.rate) -
                            row.soft.impulseScale * imp.spring;
            imp.spring += L;
            along(L);
        }
        if (dof.maxForce > 0.0f)
            solve_motor_row(imp.motor, dof.speed * row.rate, rate(), row.k, dof.maxForce * h, along);
        if (dof.motion != JointMotion3D::Limited) continue;
        if (turn) {
            solve_lower_row(imp.low, -limit_bound(row.value - dof.lower, h, false) * row.rate, rate(), row.k, along);
            solve_upper_row(imp.up, limit_bound(dof.upper - row.value, h, false) * row.rate, rate(), row.k, along);
        } else {
            solve_length_limits(j, A, B, h, row.dir, row.k, row.value, dof.lower, dof.upper, imp.low, imp.up);
        }
    }
    const Vec3 v = joint_velocity(j, A, B);
    Vec3 e{};
    for (int i = 0; i < 3; ++i)
        if (j.dof[std::size_t(i)].motion == JointMotion3D::Locked) e[i] = j.pBias[i] - dot(v, j.row[std::size_t(i)].dir);
    const Vec3 lock{dot(j.kinv[0], e), dot(j.kinv[1], e), dot(j.kinv[2], e)};
    Vec3 P{};
    for (int i = 0; i < 3; ++i) {
        if (j.dof[std::size_t(i)].motion != JointMotion3D::Locked) continue;
        j.dofImp[std::size_t(i)].lock += lock[i];
        P += j.row[std::size_t(i)].dir * lock[i];
    }
    push_pair(j, A, B, P);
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

// The accumulated impulses at the end of a sub-step are all the joint did in it (the warm start applied the old ones).
void Physics3D::measure_joints() {
    for (JointState* jp : jointOrder_) {
        JointState& j = *jp;
        if (!j.active || !j.live) continue;
        Vec3 P{}, L{};  // linear and angular, on this body
        switch (j.type) {
            case JointType3D::Hinge:
                P = -j.pImp;
                L = j.t1 * j.aImp.x + j.t2 * j.aImp.y + j.aw * (j.lowImp + j.upImp + j.motorImp);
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
        j.measured = true;
    }
}

// The force and torque of the step that has ended, and whether the joint held them.
void Physics3D::finish_reaction(World& world, JointState& j, Joint3D& jt, float dt) {
    const float per = dt > 0.0f ? 1.0f / dt : 0.0f;
    jt.reactionForce = j.sumP * per;
    jt.reactionTorque = j.sumL * per;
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
