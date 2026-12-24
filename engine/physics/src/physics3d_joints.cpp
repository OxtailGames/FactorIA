// Joint3D: hinge, ball, fixed, slider, distance and sixDof joints solved with the same sequential impulses as the
// contacts (the sixDof rows, the orientation motor and breaking are in physics3d_sixdof.cpp). Each
// sub-step the joint is linearised at the current poses (prepare_joints), the impulses of the previous sub-step are
// re-applied (warm start) and solve_joints runs one Gauss-Seidel pass per iteration of the rigid-body solver. A position
// error is fed back as a velocity (Baumgarte, kBeta / h), so a pendulum neither drifts nor gains energy.
//
// Conventions: the angle of a hinge (and the twist of a ball) is the rotation of THIS body (the one with the Joint3D)
// relative to the connected one about the axis, measured from the reference pose. Angular rows use wr = wA - wB; an
// angular impulse L acts as +L on A and -L on B. A linear impulse P of a slider or a distance joint acts as +P on A.
//
// The reference pose is the pose of the two bodies when the joint was first simulated. It is kept in Joint3D.reference
// (kRecord numbers), so a scene saved with the joint bent loads with the same limits. The record holds relative values
// only (no world position), so it needs nothing when the floating origin moves or a prefab is instanced elsewhere.
#include <algorithm>
#include <cmath>
#include <format>

#include "fa/core/log.h"
#include "joint_rows.h"
#include "physics_internal.h"

namespace fa::detail {

namespace {
// Joint3D.reference: [version, type, axis (3), anchor (3), connectedAnchor (3), autoAnchor, rotation of this body in the
// connected one's frame (x, y, z, w), value (hinge angle or ball twist in radians, slider position in meters), rest
// length of a distance joint]. The slider position and the length are counted in the owner's scale, so they follow an
// instance that is scaled. A sixDof joint adds the positions of its three translations and its swingAxis.
constexpr std::size_t kRecord = 18;
constexpr std::size_t kRecordSixDof = 24;
constexpr float kRecordVersion = 1.0f;
constexpr float kBreakGrace = 0.2f;  // seconds of simulation a joint just made or loaded does not break in
constexpr std::size_t record_size(JointType3D type) { return type == JointType3D::SixDof ? kRecordSixDof : kRecord; }

Vec3 any_perpendicular(Vec3 a) {
    const Vec3 pick = std::fabs(a.x) < 0.6f ? Vec3{1, 0, 0} : (std::fabs(a.y) < 0.6f ? Vec3{0, 1, 0} : Vec3{0, 0, 1});
    return normalize(cross(a, pick));
}

Vec3 joint_axis(const Joint3D& jt) {
    Vec3 axis = normalize(jt.axis);
    if (!(length_sq(axis) >= 0.5f)) axis = {0, 0, 1};  // zero or not finite
    return axis;
}

// A swing or twist limit in degrees as radians; 180 and more = free (pi).
float cone_radians(float deg) {
    if (!(deg < 180.0f)) return kPi;
    return radians(clamp(deg, 0.0f, kJointMaxLimit));
}

// The limits and the length of a joint as the solver reads them: swapped when given the wrong way round, clamped, in
// radians for angles (pi = free) and meters for lengths.
struct JointLimits {
    float lower, upper, swing1, swing2, twistLower, twistUpper, length;
};
JointLimits limits_of(const Joint3D& jt) {
    const bool linear = jt.type == JointType3D::Slider || jt.type == JointType3D::Distance;
    // A hinge turns without end, so its limits may span many turns.
    const float most = linear ? kJointMaxLength : 360.0f * 1e4f;
    const float lo = bounded_signed(jt.lowerLimit, most), hi = bounded_signed(jt.upperLimit, most);
    JointLimits l{};
    l.lower = linear ? std::min(lo, hi) : radians(std::min(lo, hi));
    l.upper = linear ? std::max(lo, hi) : radians(std::max(lo, hi));
    if (jt.type == JointType3D::Distance) {
        l.lower = std::max(l.lower, 0.0f);
        l.upper = std::max(l.upper, l.lower);
    }
    l.swing1 = cone_radians(jt.swingLimit);
    l.swing2 = jt.swingLimit2 > 0.0f ? cone_radians(jt.swingLimit2) : l.swing1;
    const float twistA = finite_or(jt.twistLowerLimit, -180.0f), twistB = finite_or(jt.twistUpperLimit, 180.0f);
    const float twistMin = std::min(twistA, twistB), twistMax = std::max(twistA, twistB);
    l.twistLower = twistMin > -180.0f ? radians(clamp(twistMin, -kJointMaxLimit, kJointMaxLimit)) : -kPi;
    l.twistUpper = twistMax < 180.0f ? radians(clamp(twistMax, -kJointMaxLimit, kJointMaxLimit)) : kPi;
    l.length = bounded(jt.length, kJointMaxLength);
    return l;
}

// The first direction of a ball's elliptical cone in this body's frame (Joint3D.swingAxis, or one picked for it).
Vec3 swing_axis(const Joint3D& jt, Vec3 axisA) {
    const Vec3 given = finite_vec(jt.swingAxis);
    const Vec3 wanted = given - axisA * dot(given, axisA);
    return length_sq(wanted) > 1e-8f ? normalize(wanted) : any_perpendicular(axisA);
}

bool close_to(float a, float b) { return std::fabs(a - b) <= 1e-4f * std::max(1.0f, std::fabs(a)); }
bool close_to(const float* a, Vec3 b) { return close_to(a[0], b.x) && close_to(a[1], b.y) && close_to(a[2], b.z); }

// Whether Joint3D.reference was taken with the settings the component has now.
bool record_matches(const Joint3D& jt) {
    const std::size_t size = record_size(jt.type);
    if (jt.reference.size() != size) return false;
    const float* r = jt.reference.cdata();
    for (std::size_t i = 0; i < size; ++i)
        if (!(std::fabs(r[i]) <= 1e7f)) return false;  // not finite, or nothing the engine writes
    if (r[0] != kRecordVersion || r[1] != static_cast<float>(jt.type) || jt.referenceBody != jt.connected) return false;
    if (!close_to(r + 2, finite_vec(jt.axis)) || !close_to(r + 5, finite_vec(jt.anchor)) ||
        (r[11] != 0.0f) != jt.autoAnchor)
        return false;
    if (jt.type == JointType3D::SixDof && !close_to(r + 21, finite_vec(jt.swingAxis))) return false;
    // connectedAnchor only counts in a body's frame: a world point moves with the floating origin.
    const bool usesAnchor = !jt.autoAnchor || jt.type == JointType3D::Distance;
    if (usesAnchor && !jt.connected.is_null() && !close_to(r + 8, finite_vec(jt.connectedAnchor))) return false;
    return length_sq(Vec3{r[12], r[13], r[14]}) + r[15] * r[15] > 0.5f;
}
}  // namespace

// What a joint carries over to start the next solve with.
void Physics3D::drop_impulses(JointState& j) {
    j.pImp = j.aImp = {};
    j.lowImp = j.upImp = j.motorImp = 0.0f;
    j.swingImp = j.twistLowImp = j.twistUpImp = j.rodImp = j.springImp = 0.0f;
    j.dofImp = {};
    j.driveImp = {};
}

// Faster than this a sub-step turns or moves a jointed body so far that the rows, linear in the step, feed on their own
// error (a motor asked for 10 km/s reached infinity in two steps). Whatever the numbers, no joint passes it on: the body
// is slowed, and its joints forget the impulses that took it there, which would only grow as the next steps' start.
void Physics3D::bound_joint_speeds() {
    auto bound = [](Vec3& v, float most) {
        const float size = length(v);
        if (size <= most) return false;
        v = std::isfinite(size) ? v * (most / size) : Vec3{};
        return true;
    };
    std::vector<char>& capped =
        sc_.capped;  // the joints of a body share it: all of them forget, not the first to see it
    capped.assign(bodies_.size(), 0);
    bool any = false;
    for (const JointState* j : jointOrder_) {
        if (!j->active || !j->live) continue;
        for (const std::size_t i : {j->ia, j->hasB ? j->ib : j->ia}) {
            const bool fast = bound(bodies_[i].vel, kJointMaxSpeed);
            if (!bound(bodies_[i].angVel, kJointMaxSpeed * kRadToDeg) && !fast) continue;
            capped[i] = 1;
            any = true;
        }
    }
    if (!any) return;
    for (JointState* j : jointOrder_)
        if (j->active && j->live && (capped[j->ia] || (j->hasB && capped[j->ib]))) drop_impulses(*j);
}

// Hinge angle: rotation of A relative to B about the axis, continuous (unwrapped against the previous value).
static float hinge_angle(const Vec3* RA, const Vec3* RB, const Vec3& axisA, const Vec3& refA, const Vec3& refB,
                         bool hasB, float previous) {
    const Vec3 aw = frame_to_world(RA, axisA);
    const Vec3 ra = frame_to_world(RA, refA);
    Vec3 rb = hasB ? frame_to_world(RB, refB) : refB;
    rb = rb - aw * dot(rb, aw);
    if (length_sq(rb) < 1e-8f) return previous;
    const float theta = det::atan2(dot(cross(ra, rb), aw), dot(ra, rb));  // B relative to A
    const float raw = -theta;                                             // A relative to B
    return previous + wrap_pi(raw - previous);
}

// Joint state from the poses the bodies have now: the anchors in each body's local frame (relative to its centre), the
// hinge axis and a reference vector (angle 0), the relative rotation of a fixed joint.
void Physics3D::build_joint(JointState& j, const Body& a, const Body* b, const Joint3D& jt) {
    const Vec3 scaleA = a.localScale;
    const Vec3 originA = a.center - a.offset;
    const Vec3 anchor = finite_vec(jt.anchor), connectedAnchor = finite_vec(jt.connectedAnchor);
    const Vec3 anchorW = originA + frame_to_world(a.rot, anchor * scaleA);
    const bool autoAnchor = jt.autoAnchor && jt.type != JointType3D::Distance;
    // Anchors are counted from the centre of mass, which is what the body turns about.
    j.comA = a.localCom;
    j.comB = b ? b->localCom : Vec3{};
    j.anchorA = anchor * scaleA - a.localOffset - a.localCom;
    if (b) {
        j.anchorB = autoAnchor ? world_to_frame(b->rot, anchorW - b->com())
                               : connectedAnchor * b->localScale - b->localOffset - b->localCom;
    } else {
        j.anchorB = autoAnchor ? anchorW : connectedAnchor;
    }
    const Vec3 axis = joint_axis(jt);
    j.axisA = axis;
    const Vec3 aw = frame_to_world(a.rot, axis);
    j.axisB = b ? world_to_frame(b->rot, aw) : aw;
    j.refA = any_perpendicular(axis);
    const Vec3 rw = frame_to_world(a.rot, j.refA);
    j.refB = b ? world_to_frame(b->rot, rw) : rw;
    for (int i = 0; i < 3; ++i) {
        const Vec3 bi = b ? b->rot[i] : kIdentityAxes[i];
        j.relCol[i] = world_to_frame(a.rot, bi);
    }
    j.rest = relative_rotation(a.rot, b ? b->rot : kIdentityAxes);
    const Vec3 d =
        a.com() + frame_to_world(a.rot, j.anchorA) - (b ? b->com() + frame_to_world(b->rot, j.anchorB) : j.anchorB);
    j.restLength = length(d);
    // Exactly 1 for an entity that is not scaled.
    auto usable = [](float s) { return std::isfinite(s) && s > 1e-6f ? s : 1.0f; };
    j.slideScale = usable(length(scaleA * axis) / length(axis));
    j.lengthScale = usable(length(scaleA) / length(Vec3{1, 1, 1}));
    j.translation =
        jt.type == JointType3D::Slider ? dot(d, aw) : (jt.type == JointType3D::Distance ? j.restLength : 0.0f);
    j.angle = 0.0f;
    j.stallTime = 0.0f;
    j.carriedP = j.carriedL = {};
    j.fresh = true;
    j.stepped = false;
    drop_impulses(j);
    j.n = {};
    if (jt.type == JointType3D::SixDof) {
        build_sixdof_frame(j, jt);
        for (int i = 0; i < 3; ++i) {
            const Vec3 fw = frame_to_world(a.rot, j.frame[i]);
            j.refAxis[i] = b ? world_to_frame(b->rot, fw) : fw;
            j.slide[i] = usable(length(scaleA * j.frame[i]));
            j.position[i] = dot(d, fw);
        }
    }
}

// Replaces what build_joint took from the present pose with the saved reference pose.
void Physics3D::apply_reference(JointState& j, const Body& a, const Body* b, const Joint3D& jt) {
    const float* r = jt.reference.cdata();
    j.rest = normalize(Quat{r[12], r[13], r[14], r[15]});
    j.axisB = j.rest.rotate(j.axisA);
    j.refB = j.rest.rotate(j.refA);
    const Quat inverse = j.rest.conjugate();
    for (int i = 0; i < 3; ++i) j.relCol[i] = inverse.rotate(kIdentityAxes[i]);
    j.restLength = r[17] * j.lengthScale;
    if (jt.type == JointType3D::Hinge || jt.type == JointType3D::Ball) {
        j.angle = r[16];  // the turn the hinge or twist was on: the pose alone cannot tell 200 degrees from -160
    } else if (jt.type == JointType3D::SixDof) {
        j.angle = r[16];  // the twist (sixDof: about twistAxis)
        for (int i = 0; i < 3; ++i) j.refAxis[i] = j.rest.rotate(j.frame[i]);
        if (!jt.autoAnchor) return;
        // As for a slider: the zero of each translation that is not locked is where it was.
        const Vec3 d =
            a.com() + frame_to_world(a.rot, j.anchorA) - (b ? b->com() + frame_to_world(b->rot, j.anchorB) : j.anchorB);
        Vec3 shift{};
        for (int i = 0; i < 3; ++i) {
            if (j.dof[std::size_t(i)].motion == JointMotion3D::Locked) continue;
            const Vec3 n = b ? frame_to_world(b->rot, j.refAxis[i]) : j.refAxis[i];
            j.position[i] = r[18 + i] * j.slide[i];
            shift += j.refAxis[i] * (j.position[i] - dot(d, n));
        }
        j.anchorB -= shift;
    } else if (jt.type == JointType3D::Slider && jt.autoAnchor) {
        // The bodies are where they are; the zero of the slide is where it was: move B's point back along the axis
        // (anchorB and axisB are both in B's frame).
        const Vec3 n = b ? frame_to_world(b->rot, j.axisB) : j.axisB;
        const Vec3 d =
            a.com() + frame_to_world(a.rot, j.anchorA) - (b ? b->com() + frame_to_world(b->rot, j.anchorB) : j.anchorB);
        const float slid = r[16] * j.slideScale;
        j.anchorB -= j.axisB * (slid - dot(d, n));
        j.translation = slid;
    }
}

// The record of the reference pose the state holds (Joint3D.reference).
void Physics3D::write_record(JointState& j, const Joint3D& jt) {
    const float value = j.type == JointType3D::Slider ? j.translation / j.slideScale : j.angle;
    const Vec3 axis = finite_vec(jt.axis), anchor = finite_vec(jt.anchor), other = finite_vec(jt.connectedAnchor);
    j.record = {kRecordVersion, static_cast<float>(jt.type),
                axis.x,         axis.y,
                axis.z,         anchor.x,
                anchor.y,       anchor.z,
                other.x,        other.y,
                other.z,        jt.autoAnchor ? 1.0f : 0.0f,
                j.rest.x,       j.rest.y,
                j.rest.z,       j.rest.w,
                value,          j.restLength / j.lengthScale};
    if (j.type == JointType3D::SixDof) {
        const Vec3 swing = finite_vec(jt.swingAxis);
        for (int i = 0; i < 3; ++i) j.record.push_back(j.position[i] / j.slide[i]);
        j.record.insert(j.record.end(), {swing.x, swing.y, swing.z});
    }
}

// What cannot work in the settings of a joint that is still simulated ("" = nothing).
static std::string setting_problem(const Joint3D& jt, const std::string& id) {
    const bool ball = jt.type == JointType3D::Ball;
    const bool distance = jt.type == JointType3D::Distance;
    const bool sixDof = jt.type == JointType3D::SixDof;
    const bool linear = distance || jt.type == JointType3D::Slider;
    const bool usesAxis = sixDof || jt.type == JointType3D::Hinge || jt.type == JointType3D::Slider ||
                          (ball && (jt.swingLimit < 180.0f || (jt.swingLimit2 > 0.0f && jt.swingLimit2 < 180.0f) ||
                                    jt.twistLowerLimit > -180.0f || jt.twistUpperLimit < 180.0f));
    auto text = [&](const char* what) { return std::format("entity '{}': {}", id, what); };
    if (usesAxis && !(length_sq(normalize(jt.axis)) >= 0.5f))
        return text("Joint3D.axis has no direction ([0, 0, 0] or not finite), so [0, 0, 1] is used. Set it to the "
                    "local direction the joint turns about or slides along, e.g. [0, 1, 0].");
    const float numbers[] = {jt.lowerLimit,
                             jt.upperLimit,
                             jt.motorSpeed,
                             jt.maxMotorTorque,
                             jt.swingLimit,
                             jt.swingLimit2,
                             jt.length,
                             jt.springHertz,
                             jt.dampingRatio,
                             jt.damping,
                             jt.anchor.x,
                             jt.anchor.y,
                             jt.anchor.z,
                             jt.connectedAnchor.x,
                             jt.connectedAnchor.y,
                             jt.connectedAnchor.z,
                             jt.twistLowerLimit,
                             jt.twistUpperLimit,
                             jt.axis.x,
                             jt.axis.y,
                             jt.axis.z,
                             jt.swingAxis.x,
                             jt.swingAxis.y,
                             jt.swingAxis.z};
    for (float v : numbers)
        if (!std::isfinite(v))
            return text("a Joint3D value is not a finite number (a script divided by zero?). Set it to a number.");
    const Vec3 vectors[] = {jt.linearLower,          jt.linearUpper,        jt.angularLower,
                            jt.angularUpper,         jt.linearMotorSpeed,   jt.linearMotorForce,
                            jt.angularMotorSpeed,    jt.angularMotorTorque, jt.linearSpringHertz,
                            jt.linearSpringDamping,  jt.linearSpringRest,   jt.angularSpringHertz,
                            jt.angularSpringDamping, jt.angularSpringRest,  jt.targetRotation};
    for (const Vec3& v : vectors)
        if (!std::isfinite(v.x) || !std::isfinite(v.y) || !std::isfinite(v.z))
            return text("a Joint3D value is not a finite number (a script divided by zero?). Set it to a number.");
    for (float v : {jt.motorHertz, jt.motorDampingRatio, jt.breakForce, jt.breakTorque})
        if (!std::isfinite(v))
            return text("a Joint3D value is not a finite number (a script divided by zero?). Set it to a number.");
    if (jt.motorHertz > 0.0f && !ball && !sixDof && jt.type != JointType3D::Hinge)
        return text("Joint3D.motorHertz (the orientation motor) only works on hinge, ball and sixDof joints. Set type "
                    "to one of them or motorHertz to 0.");
    if (sixDof) {
        const JointMotion3D motions[] = {jt.linearX, jt.linearY, jt.linearZ, jt.angularX, jt.angularY, jt.angularZ};
        static constexpr const char* kNames[] = {"linearX", "linearY", "linearZ", "angularX", "angularY", "angularZ"};
        for (int i = 0; i < 6; ++i) {
            const bool turn = i >= 3;
            const int c = i % 3;
            const Vec3& lower = turn ? jt.angularLower : jt.linearLower;
            const Vec3& upper = turn ? jt.angularUpper : jt.linearUpper;
            const float force = turn ? jt.angularMotorTorque[c] : jt.linearMotorForce[c];
            const float hertz = turn ? jt.angularSpringHertz[c] : jt.linearSpringHertz[c];
            if (motions[i] == JointMotion3D::Limited && lower[c] > upper[c])
                return text(std::format("Joint3D.{0}Lower.{1} is above {0}Upper.{1}, so the two are swapped. Set the "
                                        "lower limit <= the upper one.",
                                        turn ? "angular" : "linear", "xyz"[c])
                                .c_str());
            if (motions[i] == JointMotion3D::Locked && (force > 0.0f || hertz > 0.0f))
                return text(std::format("Joint3D.{} is \"locked\", so the motor and spring of that axis do nothing. "
                                        "Set it to \"free\" or \"limited\", or take them out.",
                                        kNames[i])
                                .c_str());
        }
    }
    if (jt.useLimits && !ball && !sixDof && jt.type != JointType3D::Fixed) {
        if (distance && jt.upperLimit < 0.0f)
            return text("Joint3D.upperLimit is below 0 on a distance joint: a length cannot be negative, so 0 is used. "
                        "Set upperLimit to the longest length in meters.");
        if (jt.lowerLimit > jt.upperLimit)
            return text("Joint3D.lowerLimit is above upperLimit, so the two are swapped. Set lowerLimit <= "
                        "upperLimit.");
    }
    if (ball && jt.twistLowerLimit > jt.twistUpperLimit)
        return text("Joint3D.twistLowerLimit is above twistUpperLimit, so the two are swapped. Set twistLowerLimit <= "
                    "twistUpperLimit.");
    if (jt.enableSpring && !distance)
        return text("Joint3D.enableSpring only works on a distance joint. Set type to \"distance\" or enableSpring to "
                    "false.");
    if (jt.enableSpring && !(jt.springHertz > 0.0f))
        return text("Joint3D.enableSpring is on but springHertz is 0, so there is no spring and nothing holds the "
                    "length. Set springHertz (cycles per second, e.g. 2) or enableSpring to false.");
    if (linear && jt.length < 0.0f)
        return text("Joint3D.length is negative, so the length the joint started with is used. Set it to meters, or "
                    "0.");
    return {};
}

void Physics3D::sync_joints(World& world, std::uint64_t stamp, const std::vector<Entity>& ents) {
    for (Entity e : ents) {
        const Joint3D* jt = world.get<Joint3D>(e);
        if (!jt || world.pending_destroy(e)) continue;
        const std::uint64_t key = e.bits();
        JointState& j = joints_[key];
        j.e = e;
        j.seen = stamp + 1;  // (stamp 0 would look unset)
        const std::string previousProblem = j.problem;
        j.problem.clear();
        j.active = false;
        auto ita = index_.find(key);
        if (ita == index_.end() || !bodies_[ita->second].enabled) {
            if (ita == index_.end())
                j.problem =
                    std::format("entity '{}' has a Joint3D but no RigidBody3D. Add a RigidBody3D (and a Collider3D "
                                "for its shape) to the entity that swings.",
                                world.id_of(e));
            continue;
        }
        Body& a = bodies_[ita->second];
        const Body* b = nullptr;
        j.measured = false;
        j.sumP = j.sumL = {};
        const auto wake_both = [&]() {
            wake(a);
            if (auto it = index_.find(jt->connected.bits()); it != index_.end()) wake(bodies_[it->second]);
        };
        if (jt->broken) {
            // It does nothing. Whole again, it is made as when a scene loads (from `reference`).
            if (j.built) wake_both();
            j.broken = true;
            j.built = false;
            if (Joint3D* w = world.get<Joint3D>(e)) w->reactionForce = w->reactionTorque = {};
            continue;
        }
        if (j.broken) wake_both();
        j.broken = false;
        if (!jt->connected.is_null()) {
            if (jt->connected == e) {
                j.problem =
                    std::format("entity '{}': Joint3D.connected is the entity itself. Name the OTHER body, or leave "
                                "it empty to join the world.",
                                world.id_of(e));
            } else if (!live(world, jt->connected)) {
                j.problem =
                    std::format("entity '{}': Joint3D.connected names an entity that does not exist (any more). "
                                "Set it to a living entity id, or empty for the world.",
                                world.id_of(e));
            } else if (auto itb = index_.find(jt->connected.bits()); itb == index_.end()) {
                j.problem =
                    std::format("entity '{}': the connected entity '{}' has no RigidBody3D or Collider3D, so there is "
                                "no body to join. Add one, or leave Joint3D.connected empty to join the world.",
                                world.id_of(e), world.id_of(jt->connected));
            } else {
                b = &bodies_[itb->second];
            }
        }
        if (j.problem.empty() && !a.hasShape)
            j.problem =
                std::format("entity '{}': a Joint3D needs a Collider3D on the same entity (its shape gives the body "
                            "its inertia).",
                            world.id_of(e));
        if (!j.problem.empty()) {
            if (j.problem != previousProblem) FA_ERROR("physics", "{}", j.problem);
            continue;
        }
        // An edit of what the joint is made of takes a new reference pose; a body that was only rebuilt keeps it, and so
        // does a joint built for the first time from a saved scene.
        const Vec3 anchor = finite_vec(jt->anchor), connectedAnchor = finite_vec(jt->connectedAnchor);
        const Vec3 axis = finite_vec(jt->axis), swingAxis = finite_vec(jt->swingAxis);
        const bool edited =
            j.built && (j.type != jt->type || j.conn != jt->connected || j.sigAnchor != anchor ||
                        j.sigConnAnchor != connectedAnchor || j.sigAxis != axis || j.sigAuto != jt->autoAnchor ||
                        (jt->type == JointType3D::SixDof && j.sigSwingAxis != swingAxis));
        const bool replaced = j.built && (jt->referenceBody != j.seenBody || !(jt->reference == j.seenRecord));
        const bool changed = !j.built || edited || replaced || j.seqA != a.seq || j.seqB != (b ? b->seq : 0);
        // A new reference written together with the settings it was taken with (move_joint3d_anchor) is kept: the joint is
        // not taken anew from the pose, and a sleeping pair is woken to follow the point that moved.
        const bool moved = edited && replaced && record_matches(*jt);
        if (moved) wake_both();
        // Made anew while it was holding the same two bodies the same way: what they move with is still its doing.
        const bool held = j.built && j.type == jt->type && j.conn == jt->connected;
        j.seqA = a.seq;
        j.seqB = b ? b->seq : 0;
        // A motor, a limit or the damping edited by gameplay wakes the sleeping chain: it may have to move now.
        const bool linear = jt->type == JointType3D::Slider || jt->type == JointType3D::Distance;
        const auto [lower, upper, swing1, swing2, twistLower, twistUpper, wantedLength] = limits_of(*jt);
        const float speed = finite_or(jt->motorSpeed, 0.0f);
        const float motorSpeed = bounded_signed(linear ? speed : radians(speed), kJointMaxSpeed);
        const float maxTorque = bounded(jt->maxMotorTorque, kJointMaxForce);
        const float damping = bounded(jt->damping, kJointMaxDamping);
        const float hertz = bounded_hertz(jt->springHertz);
        const float ratio = bounded(jt->dampingRatio, kJointMaxRatio);
        const float motorHertz = bounded_hertz(jt->motorHertz);
        const float motorRatio = bounded(jt->motorDampingRatio, kJointMaxRatio);
        const float breakForce = std::max(finite_or(jt->breakForce, 0.0f), 0.0f);
        const float breakTorque = std::max(finite_or(jt->breakTorque, 0.0f), 0.0f);
        const Quat target = Quat::from_euler_deg(finite_vec(jt->targetRotation));
        const std::array<Dof, 6> previousDof = j.dof;
        read_sixdof(j, *jt);
        // The target may be written every step: it wakes the bodies only when it has turned from the one that last did.
        const Quat turned = j.wokeTarget.conjugate() * target;
        const bool retarget =
            length(Vec3{turned.x, turned.y, turned.z}) > 0.0005f && motorHertz > 0.0f && maxTorque > 0.0f;
        if (j.built &&
            (replaced || j.useLimits != jt->useLimits || j.lower != lower || j.upper != upper ||
             j.useMotor != jt->useMotor || j.motorSpeed != motorSpeed || j.maxTorque != maxTorque ||
             j.damping != damping || j.swing1 != swing1 || j.swing2 != swing2 || j.twistLower != twistLower ||
             j.twistUpper != twistUpper || j.wantedLength != wantedLength || j.spring != jt->enableSpring ||
             j.hertz != hertz || j.ratio != ratio || j.sigSwingAxis != swingAxis || j.motorHertz != motorHertz ||
             j.motorRatio != motorRatio || j.breakForce != breakForce || j.breakTorque != breakTorque ||
             (jt->type == JointType3D::SixDof && j.dof != previousDof) || retarget)) {
            wake(a);
            if (b) wake(bodies_[index_[jt->connected.bits()]]);
            j.restTime = 0.0f;
            j.wokeTarget = target;
        }
        j.target = target;
        j.motorHertz = motorHertz;
        j.motorRatio = motorRatio;
        j.breakForce = breakForce;
        j.breakTorque = breakTorque;
        j.driveOn =
            (jt->type == JointType3D::Ball || jt->type == JointType3D::SixDof || jt->type == JointType3D::Hinge) &&
            motorHertz > 0.0f && maxTorque > 0.0f;
        j.damping = damping;
        j.conn = jt->connected;
        j.type = jt->type;
        j.useLimits = jt->useLimits;
        j.lower = lower;
        j.upper = upper;
        j.useMotor = jt->useMotor;
        j.motorSpeed = motorSpeed;
        j.maxTorque = maxTorque;
        j.swing1 = swing1;
        j.swing2 = swing2;
        j.twistLower = twistLower;
        j.twistUpper = twistUpper;
        j.wantedLength = wantedLength;
        j.spring = jt->enableSpring;
        j.hertz = hertz;
        j.ratio = ratio;
        j.sigSwingAxis = swingAxis;
        if (changed) {
            // Made or loaded, not rebuilt by an edit: a while in which it does not break.
            if (!j.built) j.settling = kBreakGrace;
            j.wokeTarget = target;
            j.restTime = 0.0f;
            const bool saved = moved || (!edited && record_matches(*jt));
            build_joint(j, a, b, *jt);
            if (saved) apply_reference(j, a, b, *jt);
            if (saved || held) carried_from_velocity(j, a, b);
            write_record(j, *jt);
            j.seenRecord = jt->reference;
            j.seenBody = jt->referenceBody;
            j.sigAnchor = anchor;
            j.sigConnAnchor = connectedAnchor;
            j.sigAxis = axis;
            j.sigAuto = jt->autoAnchor;
            j.built = true;
        }
        // A centre of mass moved by gameplay leaves the anchors where they are on the bodies.
        if (a.localCom != j.comA) j.anchorA += j.comA - a.localCom, j.comA = a.localCom;
        if (b && b->localCom != j.comB) j.anchorB += j.comB - b->localCom, j.comB = b->localCom;
        // The elliptical cone's first direction: in this body's frame, then carried by the connected one.
        j.swingB = j.rest.rotate(swing_axis(*jt, j.axisA));
        j.problem = setting_problem(*jt, world.id_of(e));
        if (!j.problem.empty() && j.problem != previousProblem) FA_WARN("physics", "{}", j.problem);
        if (!jt->collideConnected && b) {
            a.noCollide.push_back(b->seq);
            bodies_[index_[jt->connected.bits()]].noCollide.push_back(a.seq);
        }
        j.active = true;
    }
    for (auto it = joints_.begin(); it != joints_.end();) {
        if (it->second.seen != stamp + 1)
            it = joints_.erase(it);
        else
            ++it;
    }
    // Solve order: by the owner body's creation sequence (which follows the scene's entity order and restarts at reset()),
    // never by entity bits, so a scene simulates the same whatever the World held before it.
    jointOrder_.clear();
    for (auto& [key, j] : joints_) jointOrder_.push_back(&j);
    std::sort(jointOrder_.begin(), jointOrder_.end(), [](const JointState* a, const JointState* b) {
        return a->seqA != b->seqA ? a->seqA < b->seqA : a->e.bits() < b->e.bits();
    });
}

std::optional<Physics::JointFrame3D> Physics3D::joint_frame(const World& world, Entity e) const {
    const Joint3D* jt = world.get<Joint3D>(e);
    if (!jt || !live(world, e)) return std::nullopt;
    // A body where the entity is now (its Transform, which an editor may have moved since the last sync), with the
    // collider offset of the body the solver has: the anchors it keeps are counted from the body's centre.
    auto body_of = [&](Entity of) {
        const WorldPose pose = world_pose(world, of);
        Body body;
        for (int i = 0; i < 3; ++i) body.rot[i] = pose.axis[i];
        body.localScale = pose.scale;
        if (auto it = index_.find(of.bits()); it != index_.end()) {
            body.localOffset = bodies_[it->second].localOffset;
            body.localCom = bodies_[it->second].localCom;
            body.hasCom = bodies_[it->second].hasCom;
        }
        body.offset = frame_to_world(body.rot, body.localOffset);
        body.comW = frame_to_world(body.rot, body.localCom);
        body.center = pose.position + body.offset;
        return body;
    };
    const Body a = body_of(e);
    Body other;
    const Body* b = nullptr;
    if (!jt->connected.is_null() && jt->connected != e && live(world, jt->connected)) {
        other = body_of(jt->connected);
        b = &other;
    }
    // While the joint is being simulated, its own state; else what the solver would build from the present poses and
    // the saved reference pose.
    JointState j;
    const auto found = joints_.find(e.bits());
    const JointState* state = found != joints_.end() ? &found->second : nullptr;
    if (state && state->stepped && state->active && state->type == jt->type && state->conn == jt->connected &&
        state->sigAnchor == finite_vec(jt->anchor) && state->sigConnAnchor == finite_vec(jt->connectedAnchor) &&
        state->sigAxis == finite_vec(jt->axis) && state->sigAuto == jt->autoAnchor) {
        j = *state;
    } else {
        read_sixdof(j, *jt);  // a sixDof's reference pose depends on which of its translations are locked
        build_joint(j, a, b, *jt);
        if (record_matches(*jt)) apply_reference(j, a, b, *jt);
    }
    const Vec3* RB = b ? b->rot : kIdentityAxes;
    const JointLimits limits = limits_of(*jt);
    Physics::JointFrame3D f;
    f.type = jt->type;
    f.anchor = a.com() + frame_to_world(a.rot, j.anchorA);
    f.connectedAnchor = b ? b->com() + frame_to_world(RB, j.anchorB) : j.anchorB;
    f.axis = normalize(frame_to_world(a.rot, j.axisA));
    f.referenceAxis = normalize(frame_to_world(RB, j.axisB));
    const Vec3 zero = frame_to_world(RB, j.refB);
    f.zero = normalize(zero - f.referenceAxis * dot(zero, f.referenceAxis));
    const Vec3 s1 = frame_to_world(RB, j.rest.rotate(swing_axis(*jt, j.axisA)));
    f.swing1 = normalize(s1 - f.referenceAxis * dot(s1, f.referenceAxis));
    f.swing2 = cross(f.referenceAxis, f.swing1);
    const Vec3 d = f.anchor - f.connectedAnchor;
    if (jt->type == JointType3D::Hinge) {
        f.angle = degrees(hinge_angle(a.rot, RB, j.axisA, j.refA, j.refB, b != nullptr, j.angle));
    } else if (jt->type == JointType3D::Ball) {
        const bool free = limits.twistLower <= -kPi && limits.twistUpper >= kPi;
        f.angle = degrees(twist_angle(j.rest, a.rot, RB, j.axisA, j.angle, free));
    } else if (jt->type == JointType3D::Slider) {
        f.translation = dot(d, f.referenceAxis);
    } else if (jt->type == JointType3D::Distance) {
        f.translation = length(d);
        f.length = limits.length > 0.0f ? limits.length : j.restLength;
    } else if (jt->type == JointType3D::SixDof) {
        JointState current;  // the motions and limits of now: `j` may be the solver's, from before an edit
        read_sixdof(current, *jt);
        for (std::size_t i = 0; i < 6; ++i) {
            const Dof& dof = current.dof[i];
            f.motion[i] = dof.motion;
            f.dofLower[i] = i < 3 ? dof.lower : degrees(dof.lower);
            f.dofUpper[i] = i < 3 ? dof.upper : degrees(dof.upper);
        }
        for (std::size_t i = 0; i < 3; ++i) f.axes[i] = normalize(frame_to_world(RB, j.refAxis[i]));
        const int k = current.twistAxis;
        f.twistAxis = k;
        const bool free = current.dof[std::size_t(3 + k)].motion == JointMotion3D::Free;
        f.angle = degrees(twist_angle(j.rest, a.rot, RB, j.frame[k], j.angle, free));
    }
    const bool linear = jt->type == JointType3D::Slider || jt->type == JointType3D::Distance;
    f.useLimits = jt->useLimits;
    f.lower = linear ? limits.lower : degrees(limits.lower);
    f.upper = linear ? limits.upper : degrees(limits.upper);
    f.swingLimit1 = degrees(limits.swing1);
    f.swingLimit2 = degrees(limits.swing2);
    f.twistLower = degrees(limits.twistLower);
    f.twistUpper = degrees(limits.twistUpper);
    if (state) f.problem = state->problem;
    return f;
}

std::vector<std::string> Physics3D::joint_problems() const {
    std::vector<std::string> out;
    for (const JointState* j : jointOrder_)
        if (!j->problem.empty()) out.push_back(j->problem);
    return out;
}

// Position pass of the joint anchors: the bodies are moved and turned directly so the two anchors meet. The correction is
// never added to the velocities (Baumgarte pumped energy into a taut chain: a rope bridge never calmed down).
void Physics3D::correct_joints(float h) {
    constexpr int kPasses = 4;
    std::vector<JointFix>& fixes = sc_.fixes;
    fixes.clear();
    for (JointState* jp : jointOrder_) {
        const JointState& j = *jp;
        if (!j.active) continue;
        auto ia = index_.find(j.e.bits());
        if (ia == index_.end()) continue;
        std::size_t b = kNoBody;
        if (j.seqB != 0) {
            auto ib = index_.find(j.conn.bits());
            if (ib == index_.end()) continue;
            b = ib->second;
        }
        const Body& A = bodies_[ia->second];
        const Body* B = b != kNoBody ? &bodies_[b] : nullptr;
        if (!((A.type == BodyType::Dynamic && !A.asleep) || (B && B->type == BodyType::Dynamic && !B->asleep)))
            continue;
        if (by_position(A, B)) fixes.push_back({jp, ia->second, b});
    }
    auto fix = [&](std::size_t i) {
        const JointFix& f = fixes[i];
        correct_joint(*f.joint, bodies_[f.a], f.b != kNoBody ? &bodies_[f.b] : nullptr, h);
    };
    constexpr std::size_t kMinParallelFixes = 64;
    if (fixes.size() >= kMinParallelFixes && SolveGroups::threads()) {
        SolveGroups& groups = sc_.solveGroups;
        groups.ends.clear();
        auto owned = [&](std::size_t i) {
            return i != kNoBody && bodies_[i].type == BodyType::Dynamic ? i : SolveGroups::kNone;
        };
        for (const JointFix& f : fixes) groups.ends.push_back({owned(f.a), owned(f.b)});
        if (groups.split(bodies_.size())) {
            const auto work = [&](const std::size_t* first, const std::size_t* last) {
                const std::size_t count = std::size_t(last - first);
                for (int pass = 0; pass < kPasses; ++pass)
                    for (std::size_t oi = 0; oi < count; ++oi) fix(first[(pass & 1) ? count - 1 - oi : oi]);
            };
            groups.run("physics3d.joints", std::cref(work));
            return;
        }
    }
    for (int pass = 0; pass < kPasses; ++pass)
        for (std::size_t oi = 0; oi < fixes.size(); ++oi) fix((pass & 1) ? fixes.size() - 1 - oi : oi);
}

void Physics3D::correct_joint(JointState& j, Body& A, Body* B, float h) {
    const Vec3 rA = frame_to_world(A.rot, j.anchorA);
    Vec3 rB = B ? frame_to_world(B->rot, j.anchorB) : Vec3{};
    Vec3 err = (B ? B->com() + rB : j.anchorB) - (A.com() + rA);
    if (j.type == JointType3D::SixDof) {
        // The same for each axis: what a locked one is off, what a limited one is past, is an error.
        const Vec3 d = -err;
        Vec3 on{};
        for (int i = 0; i < 3; ++i) {
            const Dof& dof = j.dof[std::size_t(i)];
            if (dof.motion == JointMotion3D::Locked) continue;
            const Vec3 n = B ? frame_to_world(B->rot, j.refAxis[i]) : j.refAxis[i];
            const float x = dot(d, n);
            on += n * (dof.motion == JointMotion3D::Limited ? clamp(x, dof.lower, dof.upper) : x);
        }
        err = on - d;
        rB += on;
    } else if (j.type == JointType3D::Slider) {
        // Free along the axis (inside the limits): only what is off the rail, or past a limit, is an error.
        const Vec3 n = B ? frame_to_world(B->rot, j.axisB) : j.axisB;
        const Vec3 d = -err;
        const float x = dot(d, n);
        const float on = j.useLimits ? clamp(x, j.lower, j.upper) : x;
        err = n * on - d;
        rB += n * on;
    } else if (j.type == JointType3D::Distance) {
        if (j.spring && !j.useLimits) return;
        const Vec3 d = -err;
        const float len = length(d);
        if (len < 1e-6f) return;
        const float rest = j.wantedLength > 0.0f ? j.wantedLength : j.restLength;
        const float target = j.useLimits ? clamp(len, j.lower, j.upper) : rest;
        err = d * (target / len - 1.0f);
    }
    Rows6 turns;  // the rows of the rotations it locks, and how far each is off
    float off[6] = {};
    lock_errors(j, A, B, turns, off);
    const float el = length(err);
    if (turns.n > 0) {
        correct_locked(j, A, B, rA, rB, err, turns, off, h);
        return;
    }
    if (el < 1e-6f) return;
    const float cap = kJointMaxBias * h;  // never more than a bias-limited step
    Vec3 want = -err;
    if (el > cap) want = want * (cap / el);
    const float im = A.invMass + (B ? B->invMass : 0.0f);
    auto kmul = [&](Vec3 x) {
        Vec3 r = x * im + cross(inv_inertia_mul(A, cross(rA, x)), rA);
        if (B) r += cross(inv_inertia_mul(*B, cross(rB, x)), rB);
        return r;
    };
    Vec3 P;
    if (j.type == JointType3D::Distance) {
        const Vec3 n = normalize(want);
        const float k = dot(n, kmul(n));
        if (!(k > 1e-9f)) return;
        P = n * (length(want) / k);
    } else {
        const Vec3 c0 = kmul({1, 0, 0}), c1 = kmul({0, 1, 0}), c2 = kmul({0, 0, 1});
        const float det = dot(c0, cross(c1, c2));
        if (!solvable(c0, c1, c2, det)) return;
        const Vec3 k0 = cross(c1, c2) / det, k1 = cross(c2, c0) / det, k2 = cross(c0, c1) / det;
        P = {dot(k0, want), dot(k1, want), dot(k2, want)};
    }
    if (A.type == BodyType::Dynamic) {  // (as in push_at)
        A.center -= P * A.invMass;
        turn_by(A, inv_inertia_mul(A, cross(rA, -P)));
    }
    if (B && B->type == BodyType::Dynamic) {
        B->center += P * B->invMass;
        turn_by(*B, inv_inertia_mul(*B, cross(rB, P)));
    }
}

// The rotations a joint holds exactly (a hinge's two, all three of a fixed one and a slider, a sixDof's locked ones):
// their rows (angular only) and what A has to turn about each, relative to B.
void Physics3D::lock_errors(JointState& j, const Body& A, const Body* B, Rows6& rows, float* off) {
    const Vec3* RB = B ? B->rot : kIdentityAxes;
    rows.n = 0;
    if (j.type == JointType3D::Fixed || j.type == JointType3D::Slider) {
        Vec3 e{};
        for (int i = 0; i < 3; ++i) e += cross(frame_to_world(A.rot, j.relCol[i]), RB[i]) * 0.5f;
        for (int i = 0; i < 3; ++i) {
            off[rows.n] = e[i];
            rows.add({}, kIdentityAxes[i]);
        }
    } else if (j.type == JointType3D::Hinge) {
        const Vec3 aw = frame_to_world(A.rot, j.axisA), bw = B ? frame_to_world(RB, j.axisB) : j.axisB;
        const Vec3 e = cross(aw, bw), t1 = any_perpendicular(aw), t2 = cross(aw, t1);
        off[0] = dot(e, t1);
        off[1] = dot(e, t2);
        rows.add({}, t1);
        rows.add({}, t2);
        if (!j.useLimits) return;
        const float angle = hinge_angle(A.rot, RB, j.axisA, j.refA, j.refB, B != nullptr, j.angle);
        if (angle < j.lower || angle > j.upper) {
            off[rows.n] = (angle < j.lower ? j.lower : j.upper) - angle;
            rows.add({}, aw);
        }
    } else if (j.type == JointType3D::Ball) {
        if (!j.swingOn && !j.twistOn) return;
        // The cone and the twist where the bodies are now; the state keeps what the solver prepared.
        const BallRows now = ball_rows(j, frame_to_world(A.rot, j.axisA), A, B);
        if (now.swingOn && now.swingGap < 0.0f) {
            off[rows.n] = now.swingGap;
            rows.add({}, now.swingJ);
        }
        if (now.twistOn && (now.angle < j.twistLower || now.angle > j.twistUpper)) {
            off[rows.n] = ((now.angle < j.twistLower ? j.twistLower : j.twistUpper) - now.angle) * now.twistCos;
            rows.add({}, now.twistU);
        }
    } else if (j.type == JointType3D::SixDof) {
        DofRow turn[3];
        sixdof_angles(j, A, RB, turn);
        for (int i = 0; i < 3; ++i) {
            const Dof& dof = j.dof[std::size_t(3 + i)];
            if (dof.motion == JointMotion3D::Free || !(length_sq(turn[i].dir) > 1e-6f)) continue;
            float want = 0.0f;  // a locked angle
            if (dof.motion == JointMotion3D::Limited) {
                want = clamp(turn[i].value, dof.lower, dof.upper);
                if (want == turn[i].value) continue;
            }
            off[rows.n] = (want - turn[i].value) * turn[i].rate;
            rows.add({}, turn[i].dir);
        }
    }
}

// The position pass of a joint that locks rotations: its anchors and axes brought together at once, by moving and turning
// the bodies.
void Physics3D::correct_locked(const JointState& j, Body& A, Body* B, Vec3 rA, Vec3 rB, Vec3 move, const Rows6& turns,
                               const float* off, float h) {
    const float cap = kJointMaxBias * h;  // never more than a bias-limited step
    const float far = length(move);
    if (far > cap) move = move * (cap / far);
    float turnSq = 0.0f;
    for (int i = 0; i < turns.n; ++i) turnSq += off[i] * off[i];
    if (far < 1e-6f && turnSq < 1e-12f) return;
    const float shrink = turnSq > cap * cap ? cap / std::sqrt(turnSq) : 1.0f;
    Rows6 rows;
    float want[6] = {}, x[6] = {};
    for (int i = 0; i < 3; ++i) {
        want[rows.n] = move[i];
        rows.add(kIdentityAxes[i], {});
    }
    for (int i = 0; i < turns.n && rows.n < 6; ++i) {
        want[rows.n] = off[i] * shrink;
        rows.add({}, turns.ang[i]);
    }
    factor_rows(rows, A, B, rA, rB);
    rows.solve(want, x);
    Vec3 P{}, L{};
    for (int i = 0; i < rows.n; ++i) {
        P += rows.lin[i] * x[i];
        L += rows.ang[i] * x[i];
    }
    if (A.type == BodyType::Dynamic) {  // (as in push_at)
        A.center += P * A.invMass;
        turn_by(A, inv_inertia_mul(A, cross(rA, P) + L));
    }
    if (B && B->type == BodyType::Dynamic) {
        B->center -= P * B->invMass;
        turn_by(*B, -inv_inertia_mul(*B, cross(rB, P) + L));
    }
}

bool Physics3D::prepare_joints(float h) {
    bool any = false;
    correct_joints(h);
    for (JointState* jp : jointOrder_) {
        JointState& j = *jp;
        if (!j.active) continue;
        auto ia = index_.find(j.e.bits());
        if (ia == index_.end()) {
            j.active = false;
            continue;
        }
        j.ia = ia->second;
        j.hasB = j.seqB != 0 && index_.count(j.conn.bits()) != 0;
        if (j.hasB) j.ib = index_[j.conn.bits()];
        if (j.seqB != 0 && !j.hasB) {
            j.active = false;
            continue;
        }
        Body& A = bodies_[j.ia];
        Body* B = j.hasB ? &bodies_[j.ib] : nullptr;
        if (A.invMass + (B ? B->invMass : 0.0f) <= 0.0f && !A.rotDyn && !(B && B->rotDyn)) {
            j.active = false;
            continue;
        }  // nothing can move
        // A chain at rest (asleep) costs nothing: its impulses wait for the bodies to wake.
        j.live = (A.type == BodyType::Dynamic && !A.asleep) || (B && B->type == BodyType::Dynamic && !B->asleep);
        if (!j.live) continue;
        const Vec3* RA = A.rot;
        const Vec3* RB = B ? B->rot : kIdentityAxes;
        j.rA = frame_to_world(RA, j.anchorA);
        j.rB = B ? frame_to_world(RB, j.anchorB) : Vec3{};
        const bool posed = by_position(A, B);
        const float im = A.invMass + (B ? B->invMass : 0.0f);
        const bool sixDof = j.type == JointType3D::SixDof;
        const bool point = !sixDof && j.type != JointType3D::Slider && j.type != JointType3D::Distance;
        if (point) {
            if (posed) {
                // the error was already removed by correct_joints, not through the velocity
                j.pBias = {};
            } else {
                const Vec3 pA = A.com() + j.rA, pB = B ? B->com() + j.rB : j.anchorB;
                Vec3 bias = (pB - pA) * (-kJointBeta / h);
                const float bl = length(bias);
                if (bl > kJointMaxBias) bias = bias * (kJointMaxBias / bl);
                j.pBias = bias;
            }
            auto kmul = [&](Vec3 x) {
                Vec3 r = x * im + cross(inv_inertia_mul(A, cross(j.rA, x)), j.rA);
                if (B) r += cross(inv_inertia_mul(*B, cross(j.rB, x)), j.rB);
                return r;
            };
            const Vec3 c0 = kmul({1, 0, 0}), c1 = kmul({0, 1, 0}), c2 = kmul({0, 0, 1});
            const float det = dot(c0, cross(c1, c2));
            if (!solvable(c0, c1, c2, det)) {
                j.kinv[0] = j.kinv[1] = j.kinv[2] = {};
            } else {
                j.kinv[0] = cross(c1, c2) / det;
                j.kinv[1] = cross(c2, c0) / det;
                j.kinv[2] = cross(c0, c1) / det;
            }
        }
        auto ang_k = [&](Vec3 t) {
            float k = dot(t, inv_inertia_mul(A, t));
            if (B) k += dot(t, inv_inertia_mul(*B, t));
            return std::max(k, 1e-9f);
        };
        // The effective mass between two linear directions of a slider or distance row (A's lever rA, B's lever j.s).
        auto lin_k = [&](Vec3 u, Vec3 v) {
            float k = im * dot(u, v) + dot(cross(j.rA, u), inv_inertia_mul(A, cross(j.rA, v)));
            if (B) k += dot(cross(j.s, u), inv_inertia_mul(*B, cross(j.s, v)));
            return k;
        };
        j.aw = frame_to_world(RA, j.axisA);
        if (j.type == JointType3D::Hinge) {
            const Vec3 bw = B ? frame_to_world(RB, j.axisB) : j.axisB;
            const Vec3 e = cross(j.aw, bw);
            j.t1 = any_perpendicular(j.aw);
            j.t2 = cross(j.aw, j.t1);
            j.fixBias = posed ? Vec3{} : e;  // else: correct_joints
            j.lock.n = 0;
            for (int i = 0; i < 3; ++i) j.lock.add(kIdentityAxes[i], {});
            j.lock.add({}, j.t1);
            j.lock.add({}, j.t2);
            factor_rows(j.lock, A, B, j.rA, j.rB);
            j.axisRow = hold_row(j.lock, A, B, j.rA, j.rB, {}, j.aw);
            j.kAxis = ang_k(j.aw);
            j.angle = hinge_angle(RA, RB, j.axisA, j.refA, j.refB, B != nullptr, j.angle);
        } else if (j.type == JointType3D::Fixed || j.type == JointType3D::Slider) {
            Vec3 e{};
            for (int i = 0; i < 3; ++i) {
                const Vec3 desired = frame_to_world(RA, j.relCol[i]);
                e += cross(desired, B ? B->rot[i] : kIdentityAxes[i]) * 0.5f;
            }
            j.fixBias = posed ? Vec3{} : e;
            if (j.type == JointType3D::Fixed) {
                // All six rows as one block, as a sixDof with everything locked: the point and the turning solved one
                // after the other swung ever harder under a long lever.
                j.lock.n = 0;
                for (int i = 0; i < 3; ++i) j.lock.add(kIdentityAxes[i], {});
                for (int i = 0; i < 3; ++i) j.lock.add({}, kIdentityAxes[i]);
                factor_rows(j.lock, A, B, j.rA, j.rB);
            }
        } else if (j.type == JointType3D::Ball) {
            prepare_ball(j, A, B);
        } else if (sixDof) {
            prepare_sixdof(j, A, B, h);
        }
        if (j.driveOn)
            prepare_drive(j, A, B, h);
        else
            j.driveImp = {};
        if (j.type == JointType3D::Slider) {
            const Vec3 n = B ? frame_to_world(RB, j.axisB) : j.axisB;  // the rail belongs to the connected body
            const Vec3 d = A.com() + j.rA - (B ? B->com() + j.rB : j.anchorB);
            j.n = n;
            j.s = j.rB + d;  // B's lever to where A is
            j.translation = dot(d, n);
            j.t1 = any_perpendicular(n);
            j.t2 = cross(n, j.t1);
            // The two directions across the rail and the three turns, as one block.
            j.lock.n = 0;
            j.lock.add(j.t1, {});
            j.lock.add(j.t2, {});
            for (int i = 0; i < 3; ++i) j.lock.add({}, kIdentityAxes[i]);
            factor_rows(j.lock, A, B, j.rA, j.s);
            j.axisRow = hold_row(j.lock, A, B, j.rA, j.s, n, {});
            Vec3 bias{};
            if (!posed) {
                bias = (d - n * j.translation) * (-kJointBeta / h);
                const float bl = length(bias);
                if (bl > kJointMaxBias) bias = bias * (kJointMaxBias / bl);
            }
            j.pBias = bias;
            j.pImp = j.pImp - n * dot(j.pImp, n);
        } else if (j.type == JointType3D::Distance) {
            const Vec3 d = A.com() + j.rA - (B ? B->com() + j.rB : j.anchorB);
            const float len = length(d);
            // Both points together: keep the direction the joint had (or any, at the start).
            if (len > 1e-6f)
                j.n = d / len;
            else if (length_sq(j.n) < 0.5f)
                j.n = j.aw;
            j.s = j.rB;
            j.translation = len;
            j.kLin = std::max(lin_k(j.n, j.n), 1e-9f);
            j.lock.n = 0;
            j.axisRow = {j.n, {}, {}, j.kLin};
            const float rest = j.wantedLength > 0.0f ? j.wantedLength : j.restLength;
            j.lengthError = len - rest;
            j.pBias = {posed ? 0.0f : clamp(-kJointBeta / h * j.lengthError, -kJointMaxBias, kJointMaxBias), 0, 0};
            if (j.spring) j.soft = make_soft(j.hertz, j.ratio, h);
        }
        // Warm start, of the rows the settings have now only: a row that was switched off is not solved again, so its old
        // impulse would be applied for ever.
        if (!j.useMotor) j.motorImp = 0.0f;
        if (!j.useLimits) j.lowImp = j.upImp = 0.0f;
        if (!(j.twistLower > -kPi)) j.twistLowImp = 0.0f;
        if (!(j.twistUpper < kPi)) j.twistUpImp = 0.0f;
        if (sixDof) {
            warm_sixdof(j, A, B);
        } else if (point) {
            push_at(A, j.rA, -j.pImp);
            if (B) push_at(*B, j.rB, j.pImp);
        } else {
            Vec3 P;
            if (j.type == JointType3D::Slider) {
                P = j.pImp + j.n * (j.lowImp + j.upImp + j.motorImp);
            } else {
                if (j.spring || j.useLimits) j.rodImp = 0.0f;
                if (!j.spring || !(j.hertz > 0.0f)) j.springImp = 0.0f;
                P = j.n * (j.rodImp + j.springImp + j.lowImp + j.upImp);
            }
            push_at(A, j.rA, P);
            if (B) push_at(*B, j.s, -P);
        }
        Vec3 L{};
        if (j.type == JointType3D::Hinge) {
            // Kept in world space (a basis across the axis jumps as the axis swings), flattened onto the present one.
            j.aImp = j.aImp - j.aw * dot(j.aImp, j.aw);
            L = j.aImp + j.aw * (j.lowImp + j.upImp + j.motorImp) + j.driveImp;
        } else if (j.type == JointType3D::Fixed || j.type == JointType3D::Slider) {
            L = j.aImp;
        } else if (j.type == JointType3D::Ball) {
            L = j.swingJ * j.swingImp + j.twistU * (j.twistLowImp + j.twistUpImp) + j.driveImp;
        }
        push_ang(A, L);
        if (B) push_ang(*B, -L);
        // Damping: the relative turning loses a fraction per sub-step (an implicit step: stable for any value).
        j.dampImp = {};
        if (j.damping > 0.0f && j.type != JointType3D::Fixed && j.type != JointType3D::Slider) {
            const float keep = 1.0f / (1.0f + h * j.damping);
            auto relw = [&]() { return (A.angVel - (B ? B->angVel : Vec3{})) * kDegToRad; };
            if (j.type == JointType3D::Hinge) {
                const Vec3 dir = j.aw;
                const float Ld = -dot(relw(), dir) * (1.0f - keep) / j.kAxis;
                push_ang(A, dir * Ld);
                if (B) push_ang(*B, dir * -Ld);
                j.dampImp = dir * Ld;
            } else {
                for (int i = 0; i < 3; ++i) {
                    Vec3 dir{};
                    dir[i] = 1.0f;
                    const float Ld = -relw()[i] * (1.0f - keep) / ang_k(dir);
                    push_ang(A, dir * Ld);
                    if (B) push_ang(*B, dir * -Ld);
                    j.dampImp += dir * Ld;
                }
            }
        }
        any = true;
    }
    return any;
}

// The swing cone and twist rows of a ball joint at the current poses, its own axis being at `axis` now.
Physics3D::BallRows Physics3D::ball_rows(const JointState& j, Vec3 axis, const Body& A, const Body* B) {
    const Vec3* RB = B ? B->rot : kIdentityAxes;
    const bool swing = j.swing1 < kPi - 1e-4f || j.swing2 < kPi - 1e-4f;
    const bool twist = j.twistLower > -kPi + 1e-4f || j.twistUpper < kPi - 1e-4f;
    BallRows out;
    out.angle = twist_angle(j.rest, A.rot, RB, j.axisA, j.angle, j.twistLower <= -kPi && j.twistUpper >= kPi);
    auto ang_k = [&](Vec3 t) {
        float k = dot(t, inv_inertia_mul(A, t));
        if (B) k += dot(t, inv_inertia_mul(*B, t));
        return std::max(k, 1e-9f);
    };
    const Vec3 d = axis;
    const Vec3 a = frame_to_world(RB, j.axisB);  // where it was in the reference pose, carried by B
    const Vec3 s1 = frame_to_world(RB, j.swingB);
    const Vec3 s2 = cross(a, s1);
    out.swingOn = swing;
    if (swing) {
        const Vec3 c = cross(a, d);
        const float sinT = length(c);
        const float theta = det::atan2(sinT, dot(a, d));
        const Vec3 n = sinT > 1e-6f ? c / sinT : s1;  // the direction of the swing rotation
        const float cs = dot(n, s1), sn = dot(n, s2);
        const float l1 = std::max(j.swing1, 1e-3f), l2 = std::max(j.swing2, 1e-3f);
        // An elliptical cone: (swing about s1 / l1)^2 + (swing about s2 / l2)^2 <= 1.
        const float den = (l2 * cs) * (l2 * cs) + (l1 * sn) * (l1 * sn);
        const float limit = l1 * l2 / std::sqrt(den);
        const float slope = -l1 * l2 * (l1 * l1 - l2 * l2) * sn * cs / (den * std::sqrt(den));
        out.swingJ = n - cross(d, n) * clamp(slope / std::max(sinT, 0.05f), -10.0f, 10.0f);
        out.swingGap = limit - theta;
        out.swingK = ang_k(out.swingJ);
    }
    const Vec3 sum = a + d;
    const float len = length(sum);
    out.twistOn = twist && len > 1e-3f;
    if (out.twistOn) {
        out.twistU = sum / len;
        out.twistCos = 0.5f * len;  // cos(swing / 2): the twist rate is the rate about twistU divided by this
        out.twistK = ang_k(out.twistU);
    }
    return out;
}

// Those rows into the joint's state, to be solved.
void Physics3D::prepare_ball(JointState& j, const Body& A, const Body* B) {
    const BallRows rows = ball_rows(j, j.aw, A, B);
    j.angle = rows.angle;
    j.swingOn = rows.swingOn;
    j.swingJ = rows.swingJ;
    if (rows.swingOn) {
        j.swingGap = rows.swingGap;
        j.swingK = rows.swingK;
    } else {
        j.swingImp = 0.0f;
    }
    j.twistOn = rows.twistOn;
    j.twistU = rows.twistU;
    if (rows.twistOn) {
        j.twistCos = rows.twistCos;
        j.twistK = rows.twistK;
    } else {
        j.twistLowImp = j.twistUpImp = 0.0f;
    }
}

void Physics3D::solve_joints(float h, int iteration) {
    const std::size_t count = sc_.passJoints.size();
    for (std::size_t oi = 0; oi < count; ++oi)
        // Sweeps alternate direction (symmetric Gauss-Seidel): a chain's news travels both ways in two iterations.
        solve_joint(*sc_.passJoints[(iteration & 1) ? count - 1 - oi : oi], iteration, h);
}

void Physics3D::solve_joint(JointState& j, int iteration, float h) {
    Body& A = bodies_[j.ia];
    Body* B = j.hasB ? &bodies_[j.ib] : nullptr;
    if (iteration >= std::max(A.iterations, B ? B->iterations : 0)) return;  // this chain has had its iterations
    auto apply_ang = [&](Vec3 L) {                                           // +L on A, -L on B
        push_ang(A, L);
        if (B) push_ang(*B, -L);
    };
    auto wr = [&]() { return (A.angVel - (B ? B->angVel : Vec3{})) * kDegToRad; };
    if (j.type == JointType3D::SixDof) {
        solve_sixdof(j, A, B, h);
        return;
    }
    if (j.type == JointType3D::Fixed || j.type == JointType3D::Hinge) {
        // The point and the locked turning, together: one after the other swung ever harder under a long lever.
        const float gain = kJointBeta / h;
        float target[6] = {-j.pBias.x, -j.pBias.y, -j.pBias.z}, x[6] = {};
        if (j.type == JointType3D::Fixed) {
            for (int i = 0; i < 3; ++i) target[3 + i] = gain * j.fixBias[i];
        } else {
            target[3] = gain * dot(j.fixBias, j.t1);
            target[4] = gain * dot(j.fixBias, j.t2);
        }
        solve_block(j, A, B, j.rB, target, x);
        j.pImp -= Vec3{x[0], x[1], x[2]};  // as a point keeps it: -pImp on A
        if (j.type == JointType3D::Fixed)
            j.aImp += Vec3{x[3], x[4], x[5]};
        else
            j.aImp += j.t1 * x[3] + j.t2 * x[4];
    }
    // A ball's point: the two anchors move together.
    if (j.type == JointType3D::Ball) {
        const Vec3 vA = A.vel + cross(A.angVel * kDegToRad, j.rA);
        const Vec3 vB = B ? B->vel + cross(B->angVel * kDegToRad, j.rB) : Vec3{};
        const Vec3 rhs = j.pBias - (vB - vA);
        const Vec3 P{dot(j.kinv[0], rhs), dot(j.kinv[1], rhs), dot(j.kinv[2], rhs)};
        j.pImp += P;
        push_at(A, j.rA, -P);
        if (B) push_at(*B, j.rB, P);
    }
    if (j.type == JointType3D::Hinge) {
        auto along = [&](float L) { push_held(j, A, B, j.rB, j.axisRow, L); };
        const float k = j.axisRow.k;
        if (j.driveOn) solve_drive(j, A, B, h);  // before the limits, which win over it
        if (j.useMotor && k > 0.0f)
            solve_motor_row(j.motorImp, j.motorSpeed, dot(wr(), j.aw), k, j.maxTorque * h, along);
        if (j.useLimits && k > 0.0f) {
            const float lowErr = j.angle - j.lower, upErr = j.upper - j.angle;
            const bool posed = by_position(A, B);  // past a limit: then correct_joints turns it back
            const float back = posed ? 0.0f : kJointBeta / h;
            const float low = lowErr > 0.0f ? -lowErr / h : std::min(-back * lowErr, kJointMaxSpeed);
            solve_lower_row(j.lowImp, low, dot(wr(), j.aw), k, along);
            const float up = upErr > 0.0f ? upErr / h : std::max(back * upErr, -kJointMaxSpeed);
            solve_upper_row(j.upImp, up, dot(wr(), j.aw), k, along);
        }
    } else if (j.type == JointType3D::Slider) {
        solve_slider(j, A, B, h);
    } else if (j.type == JointType3D::Ball) {
        if (j.driveOn) solve_drive(j, A, B, h);  // before the limits, which win over it
        const bool posed = by_position(A, B);
        if (j.twistOn) {
            const float c = j.twistCos;
            auto twist = [&](float L) { apply_ang(j.twistU * L); };
            if (j.twistLower > -kPi)
                solve_lower_row(j.twistLowImp, -limit_bound(j.angle - j.twistLower, h, posed) * c, dot(wr(), j.twistU),
                                j.twistK, twist);
            if (j.twistUpper < kPi)
                solve_upper_row(j.twistUpImp, limit_bound(j.twistUpper - j.angle, h, posed) * c, dot(wr(), j.twistU),
                                j.twistK, twist);
        }
        if (j.swingOn)
            solve_upper_row(j.swingImp, limit_bound(j.swingGap, h, posed), dot(wr(), j.swingJ), j.swingK,
                            [&](float L) { apply_ang(j.swingJ * L); });
    } else if (j.type == JointType3D::Distance) {
        solve_distance(j, A, B, h);
    }
}

// The rows a hinge, a slider and a fixed joint hold exactly, solved as one block (j.lock): `target` is the rate each asks
// for (of A's anchor against B's, lever `leverB`), `x` what this solve adds to each row's impulse.
void Physics3D::solve_block(const JointState& j, Body& A, Body* B, Vec3 leverB, const float* target, float* x) {
    Vec3 v = A.vel + cross(A.angVel * kDegToRad, j.rA);
    if (B) v -= B->vel + cross(B->angVel * kDegToRad, leverB);
    const Vec3 w = (A.angVel - (B ? B->angVel : Vec3{})) * kDegToRad;
    float rhs[6] = {};
    for (int r = 0; r < j.lock.n; ++r) rhs[r] = target[r] - dot(v, j.lock.lin[r]) - dot(w, j.lock.ang[r]);
    j.lock.solve(rhs, x);
    Vec3 P{}, L{};
    for (int r = 0; r < j.lock.n; ++r) {
        P += j.lock.lin[r] * x[r];
        L += j.lock.ang[r] * x[r];
    }
    push_at(A, j.rA, P);
    if (B) push_at(*B, leverB, -P);
    push_ang(A, L);
    if (B) push_ang(*B, -L);
}

// The velocity of A's anchor relative to B's point (lever j.s) of a slider or distance joint.
Vec3 Physics3D::joint_velocity(const JointState& j, const Body& A, const Body* B) {
    Vec3 v = A.vel + cross(A.angVel * kDegToRad, j.rA);
    if (B) v -= B->vel + cross(B->angVel * kDegToRad, j.s);
    return v;
}

void Physics3D::push_pair(const JointState& j, Body& A, Body* B, Vec3 P) {
    push_at(A, j.rA, P);
    if (B) push_at(*B, j.s, -P);
}

void Physics3D::solve_slider(JointState& j, Body& A, Body* B, float h) {
    if (j.useMotor && j.axisRow.k > 0.0f)
        solve_motor_row(j.motorImp, j.motorSpeed, dot(joint_velocity(j, A, B), j.n), j.axisRow.k, j.maxTorque * h,
                        [&](float L) { push_held(j, A, B, j.s, j.axisRow, L); });
    else
        j.motorImp = 0.0f;
    if (j.useLimits)
        solve_length_limits(j, A, B, h, j.n, j.axisRow, j.translation, j.lower, j.upper, j.lowImp, j.upImp);
    else
        j.lowImp = j.upImp = 0.0f;
    // Across the rail and against turning, last: they win.
    const float gain = kJointBeta / h;
    const float target[6] = {dot(j.pBias, j.t1), dot(j.pBias, j.t2), gain * j.fixBias.x, gain * j.fixBias.y,
                             gain * j.fixBias.z};
    float x[6] = {};
    solve_block(j, A, B, j.s, target, x);
    j.pImp += j.t1 * x[0] + j.t2 * x[1];
    j.aImp += Vec3{x[2], x[3], x[4]};
}

void Physics3D::push_held(JointState& j, Body& A, Body* B, Vec3 leverB, const HeldRow& row, float impulse) {
    push_at(A, j.rA, row.lin * impulse);
    if (B) push_at(*B, leverB, row.lin * -impulse);
    push_ang(A, row.ang * impulse);
    if (B) push_ang(*B, row.ang * -impulse);
    Vec3 P{}, L{};
    for (int r = 0; r < j.lock.n; ++r) {
        const float x = -row.c[r] * impulse;
        if (j.type == JointType3D::SixDof) j.dofImp[std::size_t(j.lockAxis[r])].lock += x;
        P += j.lock.lin[r] * x;
        L += j.lock.ang[r] * x;
    }
    if (j.type == JointType3D::Hinge) {
        j.pImp -= P;  // as a point keeps it: -pImp on A
        j.aImp += L;
    } else if (j.type == JointType3D::Slider) {
        j.pImp += P;
        j.aImp += L;
    }
}

void Physics3D::solve_length_limits(JointState& j, Body& A, Body* B, float h, Vec3 n, const HeldRow& row, float value,
                                    float lower, float upper, float& lowImp, float& upImp) {
    if (!(row.k > 0.0f)) return;
    const bool posed = by_position(A, B);
    auto along = [&](float L) { push_held(j, A, B, j.s, row, L); };
    solve_lower_row(lowImp, -limit_bound(value - lower, h, posed), dot(joint_velocity(j, A, B), n), row.k, along);
    solve_upper_row(upImp, limit_bound(upper - value, h, posed), dot(joint_velocity(j, A, B), n), row.k, along);
}

void Physics3D::solve_distance(JointState& j, Body& A, Body* B, float h) {
    if (j.spring) {
        if (j.hertz > 0.0f) {
            const float v = dot(joint_velocity(j, A, B), j.n);
            const float pull = bounded_signed(j.soft.biasRate * j.lengthError, kJointMaxSpeed);
            const float L = -j.soft.massScale / j.kLin * (v + pull) - j.soft.impulseScale * j.springImp;
            j.springImp += L;
            push_pair(j, A, B, j.n * L);
        }
    } else if (!j.useLimits) {  // a rigid rod
        const float L = (j.pBias.x - dot(joint_velocity(j, A, B), j.n)) / j.kLin;
        j.rodImp += L;
        push_pair(j, A, B, j.n * L);
    }
    if (j.useLimits)
        solve_length_limits(j, A, B, h, j.n, j.axisRow, j.translation, j.lower, j.upper, j.lowImp, j.upImp);
}

void Physics3D::finish_joints(World& world, float dt) {
    for (JointState* jp : jointOrder_) {
        JointState& j = *jp;
        if (!j.active) continue;
        auto ia = index_.find(j.e.bits());
        if (ia == index_.end()) continue;
        const Body& A = bodies_[ia->second];
        auto ib = j.seqB != 0 ? index_.find(j.conn.bits()) : index_.end();
        const Body* B = ib != index_.end() ? &bodies_[ib->second] : nullptr;
        const Vec3* RB = B ? B->rot : kIdentityAxes;
        const Vec3 rA = frame_to_world(A.rot, j.anchorA);
        const Vec3 rB = B ? frame_to_world(RB, j.anchorB) : Vec3{};
        const Vec3 d = A.com() + rA - (B ? B->com() + rB : j.anchorB);
        float position = 0.0f, rate = 0.0f;  // what the motor drives, and how fast it moves
        if (j.type == JointType3D::Hinge) {
            j.angle = hinge_angle(A.rot, RB, j.axisA, j.refA, j.refB, B != nullptr, j.angle);
            position = j.angle;
            rate = dot((A.angVel - (B ? B->angVel : Vec3{})) * kDegToRad, normalize(frame_to_world(A.rot, j.axisA)));
        } else if (j.type == JointType3D::Ball) {
            j.angle = twist_angle(j.rest, A.rot, RB, j.axisA, j.angle, j.twistLower <= -kPi && j.twistUpper >= kPi);
        } else if (j.type == JointType3D::Slider) {
            const Vec3 n = B ? frame_to_world(RB, j.axisB) : j.axisB;
            j.translation = dot(d, n);
            position = j.translation;
            Vec3 v = A.vel + cross(A.angVel * kDegToRad, rA);
            if (B) v -= B->vel + cross(B->angVel * kDegToRad, rB + d);
            rate = dot(v, n);
        } else if (j.type == JointType3D::Distance) {
            j.translation = length(d);
        } else if (j.type == JointType3D::SixDof) {
            const bool free = j.dof[std::size_t(3 + j.twistAxis)].motion == JointMotion3D::Free;
            j.angle = twist_angle(j.rest, A.rot, RB, j.frame[j.twistAxis], j.angle, free);
            for (int i = 0; i < 3; ++i) j.position[i] = dot(d, B ? frame_to_world(RB, j.refAxis[i]) : j.refAxis[i]);
        }
        // Is the orientation motor where it can get? Within half a degree of its target, or stopped short of it.
        if (j.driveOn && j.measured) {
            const Quat q = relative_rotation(A.rot, RB) * (j.rest * j.target).conjugate();
            const Vec3 w = (A.angVel - (B ? B->angVel : Vec3{})) * kDegToRad;
            const float off = j.type == JointType3D::Hinge ? std::fabs(dot(Vec3{q.x, q.y, q.z}, j.axisB))
                                                           : length(Vec3{q.x, q.y, q.z});
            // Not moving is slow AND no nearer or further than when the count began: a soft motor far from its target
            // creeps there more slowly than any speed one would call still.
            if (off <= 0.005f || (length(w) <= 0.01f && std::fabs(off - j.restError) <= 5e-5f)) {
                j.restTime += dt;
            } else {
                j.restTime = 0.0f;
                j.restError = off;
            }
        }
        // Stalled: the motor pushes but the joint does not move (a wall in the way, too little torque). A joint that
        // reached its limit has arrived, it is not stalled. The sleeping chain keeps its last verdict (motors keep
        // their bodies awake, so this only happens when the motor was switched off).
        const float target = std::fabs(j.motorSpeed);
        const bool motorised = j.type == JointType3D::Hinge || j.type == JointType3D::Slider;
        if (j.live) {
            bool driving = motorised && j.useMotor && target > 1e-4f && j.maxTorque > 0.0f;
            if (driving && j.useLimits) {
                const float margin = j.type == JointType3D::Hinge ? 0.01f : 0.001f;
                if ((j.motorSpeed > 0.0f && position >= j.upper - margin) ||
                    (j.motorSpeed < 0.0f && position <= j.lower + margin))
                    driving = false;
            }
            if (driving && std::fabs(rate) < 0.1f * target)
                j.stallTime += dt;
            else
                j.stallTime = 0.0f;
        } else if (!j.useMotor) {
            j.stallTime = 0.0f;
        }
        j.stepped = true;
        if (Joint3D* jt = world.get<Joint3D>(j.e)) {
            jt->angle = j.type == JointType3D::Hinge || j.type == JointType3D::SixDof ? degrees(j.angle) : 0.0f;
            jt->translation = j.type == JointType3D::Slider || j.type == JointType3D::Distance ? j.translation : 0.0f;
            jt->stalled = j.stallTime >= 0.25f;
            // The reference pose, saved with the scene. Only here, in a step: an editor that only looks changes nothing.
            if (j.record.size() == record_size(j.type)) {
                j.record[16] = j.type == JointType3D::Slider ? j.translation / j.slideScale : j.angle;
                if (j.type == JointType3D::SixDof)
                    for (int i = 0; i < 3; ++i) j.record[std::size_t(18 + i)] = j.position[i] / j.slide[i];
                jt->reference.assign(j.record.data(), j.record.size());
                jt->referenceBody = j.conn;
                j.seenRecord = jt->reference;  // (assigning equal contents is no change)
                j.seenBody = j.conn;
            }
            if (j.measured)
                finish_reaction(world, j, *jt, dt);
            else
                j.carriedP = j.carriedL = {};  // asleep: the bodies have no velocity left
        }
    }
}

}  // namespace fa::detail

namespace fa {

// The record layout of Joint3D.reference is described at the top of this file.
void write_joint3d_reference(Joint3D& joint, Quat rest) {
    using namespace detail;
    const Vec3 axis = finite_vec(joint.axis), anchor = finite_vec(joint.anchor),
               other = finite_vec(joint.connectedAnchor);
    const Quat q = normalize(rest);
    std::vector<float> r = {kRecordVersion,
                            static_cast<float>(joint.type),
                            axis.x,
                            axis.y,
                            axis.z,
                            anchor.x,
                            anchor.y,
                            anchor.z,
                            other.x,
                            other.y,
                            other.z,
                            joint.autoAnchor ? 1.0f : 0.0f,
                            q.x,
                            q.y,
                            q.z,
                            q.w,
                            0.0f,
                            0.0f};
    if (joint.type == JointType3D::SixDof) {
        const Vec3 swing = finite_vec(joint.swingAxis);
        r.insert(r.end(), {0.0f, 0.0f, 0.0f, swing.x, swing.y, swing.z});
    }
    joint.reference.assign(r.data(), r.size());
    joint.referenceBody = joint.connected;
}

void move_joint3d_anchor(Joint3D& joint, Vec3 connectedAnchor) {
    const bool record = detail::record_matches(joint);
    joint.connectedAnchor = connectedAnchor;
    if (!record) return;
    std::vector<float> r(joint.reference.cdata(), joint.reference.cdata() + joint.reference.size());
    r[8] = connectedAnchor.x;
    r[9] = connectedAnchor.y;
    r[10] = connectedAnchor.z;
    joint.reference.assign(r.data(), r.size());
}

}  // namespace fa
