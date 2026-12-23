// Joint3D: hinge, ball, fixed, slider and distance joints solved with the same sequential impulses as the contacts. Each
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
#include "physics_internal.h"

namespace fa::detail {

namespace {
constexpr float kBeta = 0.2f;        // fraction of a position error removed per sub-step
constexpr float kMaxBias = 10.0f;    // fastest correction of a position error (m/s, rad/s)
constexpr float kMaxLimit = 179.0f;  // degrees: the widest swing or twist limit that is not "free" (180)

// Joint3D.reference: [version, type, axis (3), anchor (3), connectedAnchor (3), autoAnchor, rotation of this body in the
// connected one's frame (x, y, z, w), value (hinge angle or ball twist in radians, slider position in meters), rest
// length of a distance joint]. The slider position and the length are counted in the owner's scale, so they follow an
// instance that is scaled.
constexpr std::size_t kRecord = 18;
constexpr float kRecordVersion = 1.0f;

// A joint of a chain (three or more jointed dynamic bodies, see kChainIterations): its anchors are brought together by
// moving the bodies, not through the velocity.
template <class B>
bool in_chain(const B& a, const B* b) {
    return a.chainDrag > 0.0f || (b && b->chainDrag > 0.0f);
}

Vec3 any_perpendicular(Vec3 a) {
    const Vec3 pick = std::fabs(a.x) < 0.6f ? Vec3{1, 0, 0} : (std::fabs(a.y) < 0.6f ? Vec3{0, 1, 0} : Vec3{0, 0, 1});
    return normalize(cross(a, pick));
}

float wrap_pi(float a) {
    a = std::fmod(a + kPi, kTau);
    if (a < 0.0f) a += kTau;
    return a - kPi;
}

// Can a point constraint's matrix (columns c0, c1, c2) be inverted? Relative to its own size, which is about 1 / mass on
// the diagonal: an absolute limit let go of every body over some ten tonnes.
bool solvable(Vec3 c0, Vec3 c1, Vec3 c2, float det) { return std::fabs(det) > 1e-9f * c0.x * c1.y * c2.z; }
float finite_or(float v, float fallback) { return std::isfinite(v) ? v : fallback; }
// What a joint is made of, with 0 for a number that is not finite: a NaN would make NaN velocities, and compares
// different from itself, which would rebuild the joint every step and keep its bodies awake.
Vec3 finite_vec(Vec3 v) { return {finite_or(v.x, 0.0f), finite_or(v.y, 0.0f), finite_or(v.z, 0.0f)}; }

Vec3 joint_axis(const Joint3D& jt) {
    Vec3 axis = normalize(jt.axis);
    if (!(length_sq(axis) >= 0.5f)) axis = {0, 0, 1};  // zero or not finite
    return axis;
}

// A swing or twist limit in degrees as radians; 180 and more = free (pi).
float cone_radians(float deg) {
    if (!(deg < 180.0f)) return kPi;
    return radians(clamp(deg, 0.0f, kMaxLimit));
}

// The limits and the length of a joint as the solver reads them: swapped when given the wrong way round, clamped, in
// radians for angles (pi = free) and meters for lengths.
struct JointLimits {
    float lower, upper, swing1, swing2, twistLower, twistUpper, length;
};
JointLimits limits_of(const Joint3D& jt) {
    const bool linear = jt.type == JointType3D::Slider || jt.type == JointType3D::Distance;
    const float lo = finite_or(jt.lowerLimit, 0.0f), hi = finite_or(jt.upperLimit, 0.0f);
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
    l.twistLower = twistMin > -180.0f ? radians(clamp(twistMin, -kMaxLimit, kMaxLimit)) : -kPi;
    l.twistUpper = twistMax < 180.0f ? radians(clamp(twistMax, -kMaxLimit, kMaxLimit)) : kPi;
    l.length = std::max(finite_or(jt.length, 0.0f), 0.0f);
    return l;
}

// The first direction of a ball's elliptical cone in this body's frame (Joint3D.swingAxis, or one picked for it).
Vec3 swing_axis(const Joint3D& jt, Vec3 axisA) {
    const Vec3 given = finite_vec(jt.swingAxis);
    const Vec3 wanted = given - axisA * dot(given, axisA);
    return length_sq(wanted) > 1e-8f ? normalize(wanted) : any_perpendicular(axisA);
}

// How fast a one-sided row may approach (err > 0, still inside the limit) or must return (err < 0). The position error of
// a chain is removed by correct_joints, so its rows only stop the motion.
float limit_bound(float err, float h, bool chain) {
    if (err > 0.0f) return err / h;
    return chain ? 0.0f : std::max(kBeta * err / h, -kMaxBias);
}

bool close_to(float a, float b) { return std::fabs(a - b) <= 1e-4f * std::max(1.0f, std::fabs(a)); }
bool close_to(const float* a, Vec3 b) { return close_to(a[0], b.x) && close_to(a[1], b.y) && close_to(a[2], b.z); }

// Whether Joint3D.reference was taken with the settings the component has now.
bool record_matches(const Joint3D& jt) {
    if (jt.reference.size() != kRecord) return false;
    const float* r = jt.reference.cdata();
    for (std::size_t i = 0; i < kRecord; ++i)
        if (!std::isfinite(r[i])) return false;
    if (r[0] != kRecordVersion || r[1] != static_cast<float>(jt.type) || jt.referenceBody != jt.connected) return false;
    if (!close_to(r + 2, finite_vec(jt.axis)) || !close_to(r + 5, finite_vec(jt.anchor)) ||
        (r[11] != 0.0f) != jt.autoAnchor)
        return false;
    // connectedAnchor only counts in a body's frame: a world point moves with the floating origin.
    const bool usesAnchor = !jt.autoAnchor || jt.type == JointType3D::Distance;
    if (usesAnchor && !jt.connected.is_null() && !close_to(r + 8, finite_vec(jt.connectedAnchor))) return false;
    return length_sq(Vec3{r[12], r[13], r[14]}) + r[15] * r[15] > 0.5f;
}
}  // namespace

// An impulse at offset r from the body's centre, and a pure angular impulse.
void Physics3D::push_at(Body& b, Vec3 r, Vec3 impulse) {
    b.vel += impulse * b.invMass;
    b.angVel += inv_inertia_mul(b, cross(r, impulse)) * kRadToDeg;
}
void Physics3D::push_ang(Body& b, Vec3 L) { b.angVel += inv_inertia_mul(b, L) * kRadToDeg; }

// The rotation of A in B's frame (B = the world when there is none).
static Quat relative_rotation(const Vec3* RA, const Vec3* RB) {
    const Vec3 c[3] = {world_to_frame(RB, RA[0]), world_to_frame(RB, RA[1]), world_to_frame(RB, RA[2])};
    return quat_of(c);
}

// The twist of A about its axis since the reference pose (swing-twist decomposition): continuous, so a limit near half a
// turn holds. With no limit on either side (`free`) it stays in (-pi, pi], or a limit set later would unwind every turn
// made before.
static float twist_angle(Quat ref, const Vec3* RA, const Vec3* RB, Vec3 axisA, float previous, bool free) {
    Quat q = ref.conjugate() * relative_rotation(RA, RB);
    if (q.w < 0.0f) q = {-q.x, -q.y, -q.z, -q.w};
    const float s = dot(Vec3{q.x, q.y, q.z}, axisA);
    if (s * s + q.w * q.w < 1e-6f) return previous;  // swung half a turn: the twist is undefined there
    const float twist = 2.0f * det::atan2(s, q.w);
    if (free) return -wrap_pi(-twist);
    return previous + wrap_pi(twist - previous);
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
    j.anchorA = anchor * scaleA - a.localOffset;
    if (b) {
        j.anchorB =
            autoAnchor ? world_to_frame(b->rot, anchorW - b->center) : connectedAnchor * b->localScale - b->localOffset;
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
        a.center + frame_to_world(a.rot, j.anchorA) - (b ? b->center + frame_to_world(b->rot, j.anchorB) : j.anchorB);
    j.restLength = length(d);
    // Exactly 1 for an entity that is not scaled.
    auto usable = [](float s) { return std::isfinite(s) && s > 1e-6f ? s : 1.0f; };
    j.slideScale = usable(length(scaleA * axis) / length(axis));
    j.lengthScale = usable(length(scaleA) / length(Vec3{1, 1, 1}));
    j.translation =
        jt.type == JointType3D::Slider ? dot(d, aw) : (jt.type == JointType3D::Distance ? j.restLength : 0.0f);
    j.angle = 0.0f;
    j.stallTime = 0.0f;
    j.stepped = false;
    j.pImp = j.aImp = {};
    j.lowImp = j.upImp = j.motorImp = 0.0f;
    j.swingImp = j.twistLowImp = j.twistUpImp = j.rodImp = j.springImp = 0.0f;
    j.n = {};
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
    } else if (jt.type == JointType3D::Slider && jt.autoAnchor) {
        // The bodies are where they are; the zero of the slide is where it was: move B's point back along the axis
        // (anchorB and axisB are both in B's frame).
        const Vec3 n = b ? frame_to_world(b->rot, j.axisB) : j.axisB;
        const Vec3 d = a.center + frame_to_world(a.rot, j.anchorA) -
                       (b ? b->center + frame_to_world(b->rot, j.anchorB) : j.anchorB);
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
}

// What cannot work in the settings of a joint that is still simulated ("" = nothing).
static std::string setting_problem(const Joint3D& jt, const std::string& id) {
    const bool ball = jt.type == JointType3D::Ball;
    const bool distance = jt.type == JointType3D::Distance;
    const bool linear = distance || jt.type == JointType3D::Slider;
    const bool usesAxis = jt.type == JointType3D::Hinge || jt.type == JointType3D::Slider ||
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
    if (jt.useLimits && !ball && jt.type != JointType3D::Fixed) {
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
                        j.sigConnAnchor != connectedAnchor || j.sigAxis != axis || j.sigAuto != jt->autoAnchor);
        const bool replaced = j.built && (jt->referenceBody != j.seenBody || !(jt->reference == j.seenRecord));
        const bool changed = !j.built || edited || replaced || j.seqA != a.seq || j.seqB != (b ? b->seq : 0);
        j.seqA = a.seq;
        j.seqB = b ? b->seq : 0;
        // A motor, a limit or the damping edited by gameplay wakes the sleeping chain: it may have to move now.
        const bool linear = jt->type == JointType3D::Slider || jt->type == JointType3D::Distance;
        const auto [lower, upper, swing1, swing2, twistLower, twistUpper, wantedLength] = limits_of(*jt);
        const float speed = finite_or(jt->motorSpeed, 0.0f);
        const float motorSpeed = linear ? speed : radians(speed);
        const float maxTorque = std::max(finite_or(jt->maxMotorTorque, 0.0f), 0.0f);
        const float damping = std::max(finite_or(jt->damping, 0.0f), 0.0f);
        const float hertz = std::max(finite_or(jt->springHertz, 0.0f), 0.0f);
        const float ratio = std::max(finite_or(jt->dampingRatio, 0.0f), 0.0f);
        if (j.built &&
            (replaced || j.useLimits != jt->useLimits || j.lower != lower || j.upper != upper ||
             j.useMotor != jt->useMotor || j.motorSpeed != motorSpeed || j.maxTorque != maxTorque ||
             j.damping != damping || j.swing1 != swing1 || j.swing2 != swing2 || j.twistLower != twistLower ||
             j.twistUpper != twistUpper || j.wantedLength != wantedLength || j.spring != jt->enableSpring ||
             j.hertz != hertz || j.ratio != ratio || j.sigSwingAxis != swingAxis)) {
            wake(a);
            if (b) wake(bodies_[index_[jt->connected.bits()]]);
        }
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
            const bool saved = !edited && record_matches(*jt);
            build_joint(j, a, b, *jt);
            if (saved) apply_reference(j, a, b, *jt);
            write_record(j, *jt);
            j.seenRecord = jt->reference;
            j.seenBody = jt->referenceBody;
            j.sigAnchor = anchor;
            j.sigConnAnchor = connectedAnchor;
            j.sigAxis = axis;
            j.sigAuto = jt->autoAnchor;
            j.built = true;
        }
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
        if (auto it = index_.find(of.bits()); it != index_.end()) body.localOffset = bodies_[it->second].localOffset;
        body.offset = frame_to_world(body.rot, body.localOffset);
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
        build_joint(j, a, b, *jt);
        if (record_matches(*jt)) apply_reference(j, a, b, *jt);
    }
    const Vec3* RB = b ? b->rot : kIdentityAxes;
    const JointLimits limits = limits_of(*jt);
    Physics::JointFrame3D f;
    f.type = jt->type;
    f.anchor = a.center + frame_to_world(a.rot, j.anchorA);
    f.connectedAnchor = b ? b->center + frame_to_world(RB, j.anchorB) : j.anchorB;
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
    const std::size_t count = jointOrder_.size();
    for (int pass = 0; pass < kPasses; ++pass) {
        for (std::size_t oi = 0; oi < count; ++oi) {
            JointState& j = *jointOrder_[(pass & 1) ? count - 1 - oi : oi];
            if (!j.active) continue;
            auto ia = index_.find(j.e.bits());
            if (ia == index_.end()) continue;
            Body& A = bodies_[ia->second];
            Body* B = nullptr;
            if (j.seqB != 0) {
                auto ib = index_.find(j.conn.bits());
                if (ib == index_.end()) continue;
                B = &bodies_[ib->second];
            }
            if (!((A.type == BodyType::Dynamic && !A.asleep) || (B && B->type == BodyType::Dynamic && !B->asleep)))
                continue;
            if (!in_chain(A, B)) continue;
            const Vec3 rA = frame_to_world(A.rot, j.anchorA);
            Vec3 rB = B ? frame_to_world(B->rot, j.anchorB) : Vec3{};
            Vec3 err = (B ? B->center + rB : j.anchorB) - (A.center + rA);
            if (j.type == JointType3D::Slider) {
                // Free along the axis (inside the limits): only what is off the rail, or past a limit, is an error.
                const Vec3 n = B ? frame_to_world(B->rot, j.axisB) : j.axisB;
                const Vec3 d = -err;
                const float x = dot(d, n);
                const float on = j.useLimits ? clamp(x, j.lower, j.upper) : x;
                err = n * on - d;
                rB += n * on;
            } else if (j.type == JointType3D::Distance) {
                if (j.spring && !j.useLimits) continue;
                const Vec3 d = -err;
                const float len = length(d);
                if (len < 1e-6f) continue;
                const float rest = j.wantedLength > 0.0f ? j.wantedLength : j.restLength;
                const float target = j.useLimits ? clamp(len, j.lower, j.upper) : rest;
                err = d * (target / len - 1.0f);
            }
            const float el = length(err);
            if (el < 1e-6f) continue;
            const float cap = kMaxBias * h;  // never more than a bias-limited step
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
                if (!(k > 1e-9f)) continue;
                P = n * (length(want) / k);
            } else {
                const Vec3 c0 = kmul({1, 0, 0}), c1 = kmul({0, 1, 0}), c2 = kmul({0, 0, 1});
                const float det = dot(c0, cross(c1, c2));
                if (!solvable(c0, c1, c2, det)) continue;
                const Vec3 k0 = cross(c1, c2) / det, k1 = cross(c2, c0) / det, k2 = cross(c0, c1) / det;
                P = {dot(k0, want), dot(k1, want), dot(k2, want)};
            }
            A.center -= P * A.invMass;
            turn_by(A, inv_inertia_mul(A, cross(rA, -P)));
            if (B) {
                B->center += P * B->invMass;
                turn_by(*B, inv_inertia_mul(*B, cross(rB, P)));
            }
        }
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
        const bool chain = in_chain(A, B);
        const float im = A.invMass + (B ? B->invMass : 0.0f);
        const bool point = j.type != JointType3D::Slider && j.type != JointType3D::Distance;
        if (point) {
            if (chain) {
                // the error of a chain's joints was already removed by correct_joints, not through the velocity
                j.pBias = {};
            } else {
                const Vec3 pA = A.center + j.rA, pB = B ? B->center + j.rB : j.anchorB;
                Vec3 bias = (pB - pA) * (-kBeta / h);
                const float bl = length(bias);
                if (bl > kMaxBias) bias = bias * (kMaxBias / bl);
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
            j.fixBias = e;
            j.k1 = ang_k(j.t1);
            j.k2 = ang_k(j.t2);
            j.kAxis = ang_k(j.aw);
            j.angle = hinge_angle(RA, RB, j.axisA, j.refA, j.refB, B != nullptr, j.angle);
        } else if (j.type == JointType3D::Fixed || j.type == JointType3D::Slider) {
            Vec3 e{};
            for (int i = 0; i < 3; ++i) {
                const Vec3 desired = frame_to_world(RA, j.relCol[i]);
                e += cross(desired, B ? B->rot[i] : kIdentityAxes[i]) * 0.5f;
            }
            j.fixBias = e;
            j.k1 = ang_k({1, 0, 0});
            j.k2 = ang_k({0, 1, 0});
            j.kAxis = ang_k({0, 0, 1});
        } else if (j.type == JointType3D::Ball) {
            prepare_ball(j, A, B);
        }
        if (j.type == JointType3D::Slider) {
            const Vec3 n = B ? frame_to_world(RB, j.axisB) : j.axisB;  // the rail belongs to the connected body
            const Vec3 d = A.center + j.rA - (B ? B->center + j.rB : j.anchorB);
            j.n = n;
            j.s = j.rB + d;  // B's lever to where A is
            j.translation = dot(d, n);
            j.t1 = any_perpendicular(n);
            j.t2 = cross(n, j.t1);
            j.kp11 = lin_k(j.t1, j.t1);
            j.kp12 = lin_k(j.t1, j.t2);
            j.kp22 = lin_k(j.t2, j.t2);
            j.kLin = std::max(lin_k(n, n), 1e-9f);
            Vec3 bias{};
            if (!chain) {
                bias = (d - n * j.translation) * (-kBeta / h);
                const float bl = length(bias);
                if (bl > kMaxBias) bias = bias * (kMaxBias / bl);
            }
            j.pBias = bias;
            j.pImp = j.pImp - n * dot(j.pImp, n);
        } else if (j.type == JointType3D::Distance) {
            const Vec3 d = A.center + j.rA - (B ? B->center + j.rB : j.anchorB);
            const float len = length(d);
            // Both points together: keep the direction the joint had (or any, at the start).
            if (len > 1e-6f)
                j.n = d / len;
            else if (length_sq(j.n) < 0.5f)
                j.n = j.aw;
            j.s = j.rB;
            j.translation = len;
            j.kLin = std::max(lin_k(j.n, j.n), 1e-9f);
            const float rest = j.wantedLength > 0.0f ? j.wantedLength : j.restLength;
            j.lengthError = len - rest;
            j.pBias = {chain ? 0.0f : clamp(-kBeta / h * j.lengthError, -kMaxBias, kMaxBias), 0, 0};
            if (j.spring) j.soft = make_soft(j.hertz, j.ratio, h);
        }
        // Warm start, of the rows the settings have now only: a row that was switched off is not solved again, so its old
        // impulse would be applied for ever.
        if (!j.useMotor) j.motorImp = 0.0f;
        if (!j.useLimits) j.lowImp = j.upImp = 0.0f;
        if (!(j.twistLower > -kPi)) j.twistLowImp = 0.0f;
        if (!(j.twistUpper < kPi)) j.twistUpImp = 0.0f;
        if (point) {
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
            L = j.t1 * j.aImp.x + j.t2 * j.aImp.y + j.aw * (j.lowImp + j.upImp + j.motorImp);
        } else if (j.type == JointType3D::Fixed || j.type == JointType3D::Slider) {
            L = j.aImp;
        } else if (j.type == JointType3D::Ball) {
            L = j.swingJ * j.swingImp + j.twistU * (j.twistLowImp + j.twistUpImp);
        }
        push_ang(A, L);
        if (B) push_ang(*B, -L);
        // Damping: the relative turning loses a fraction per sub-step (an implicit step: stable for any value).
        if (j.damping > 0.0f && j.type != JointType3D::Fixed && j.type != JointType3D::Slider) {
            const float keep = 1.0f / (1.0f + h * j.damping);
            auto relw = [&]() { return (A.angVel - (B ? B->angVel : Vec3{})) * kDegToRad; };
            if (j.type == JointType3D::Hinge) {
                const Vec3 dir = j.aw;
                const float Ld = -dot(relw(), dir) * (1.0f - keep) / j.kAxis;
                push_ang(A, dir * Ld);
                if (B) push_ang(*B, dir * -Ld);
            } else {
                for (int i = 0; i < 3; ++i) {
                    Vec3 dir{};
                    dir[i] = 1.0f;
                    const float Ld = -relw()[i] * (1.0f - keep) / ang_k(dir);
                    push_ang(A, dir * Ld);
                    if (B) push_ang(*B, dir * -Ld);
                }
            }
        }
        any = true;
    }
    return any;
}

// The swing cone and twist rows of a ball joint at the current poses.
void Physics3D::prepare_ball(JointState& j, const Body& A, const Body* B) {
    const Vec3* RB = B ? B->rot : kIdentityAxes;
    const bool swing = j.swing1 < kPi - 1e-4f || j.swing2 < kPi - 1e-4f;
    const bool twist = j.twistLower > -kPi + 1e-4f || j.twistUpper < kPi - 1e-4f;
    j.angle = twist_angle(j.rest, A.rot, RB, j.axisA, j.angle, j.twistLower <= -kPi && j.twistUpper >= kPi);
    auto ang_k = [&](Vec3 t) {
        float k = dot(t, inv_inertia_mul(A, t));
        if (B) k += dot(t, inv_inertia_mul(*B, t));
        return std::max(k, 1e-9f);
    };
    const Vec3 d = j.aw;                         // the axis now
    const Vec3 a = frame_to_world(RB, j.axisB);  // where it was in the reference pose, carried by B
    const Vec3 s1 = frame_to_world(RB, j.swingB);
    const Vec3 s2 = cross(a, s1);
    j.swingOn = swing;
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
        j.swingJ = n - cross(d, n) * clamp(slope / std::max(sinT, 0.05f), -10.0f, 10.0f);
        j.swingGap = limit - theta;
        j.swingK = ang_k(j.swingJ);
    } else {
        j.swingImp = 0.0f;
        j.swingJ = {};
    }
    const Vec3 sum = a + d;
    const float len = length(sum);
    j.twistOn = twist && len > 1e-3f;
    if (j.twistOn) {
        j.twistU = sum / len;
        j.twistCos = 0.5f * len;  // cos(swing / 2): the twist rate is the rate about twistU divided by this
        j.twistK = ang_k(j.twistU);
    } else {
        j.twistLowImp = j.twistUpImp = 0.0f;
        j.twistU = {};
    }
}

void Physics3D::solve_joints(float h, int iteration) {
    const std::size_t count = jointOrder_.size();
    for (std::size_t oi = 0; oi < count; ++oi) {
        // Sweeps alternate direction (symmetric Gauss-Seidel): a chain's news travels both ways in two iterations.
        JointState& j = *jointOrder_[(iteration & 1) ? count - 1 - oi : oi];
        if (!j.active || !j.live) continue;
        Body& A = bodies_[j.ia];
        Body* B = j.hasB ? &bodies_[j.ib] : nullptr;
        if (iteration >= std::max(A.iterations, B ? B->iterations : 0)) continue;  // this chain has had its iterations
        auto apply_ang = [&](Vec3 L) {                                             // +L on A, -L on B
            push_ang(A, L);
            if (B) push_ang(*B, -L);
        };
        auto wr = [&]() { return (A.angVel - (B ? B->angVel : Vec3{})) * kDegToRad; };
        // Point: the two anchors move together.
        if (j.type != JointType3D::Slider && j.type != JointType3D::Distance) {
            const Vec3 vA = A.vel + cross(A.angVel * kDegToRad, j.rA);
            const Vec3 vB = B ? B->vel + cross(B->angVel * kDegToRad, j.rB) : Vec3{};
            const Vec3 rhs = j.pBias - (vB - vA);
            const Vec3 P{dot(j.kinv[0], rhs), dot(j.kinv[1], rhs), dot(j.kinv[2], rhs)};
            j.pImp += P;
            push_at(A, j.rA, -P);
            if (B) push_at(*B, j.rB, P);
        }
        if (j.type == JointType3D::Hinge) {
            const float gain = kBeta / h;
            const Vec3 ts[2] = {j.t1, j.t2};
            const float ks[2] = {j.k1, j.k2};
            for (int i = 0; i < 2; ++i) {
                const float target = gain * dot(j.fixBias, ts[i]);
                const float L = (target - dot(wr(), ts[i])) / ks[i];
                j.aImp[i] += L;
                apply_ang(ts[i] * L);
            }
            if (j.useMotor) {
                const float L = (j.motorSpeed - dot(wr(), j.aw)) / j.kAxis;
                const float cap = j.maxTorque * h;
                const float next = clamp(j.motorImp + L, -cap, cap);
                apply_ang(j.aw * (next - j.motorImp));
                j.motorImp = next;
            }
            if (j.useLimits) {
                const float lowErr = j.angle - j.lower, upErr = j.upper - j.angle;
                {
                    const float bound = lowErr > 0.0f ? -lowErr / h : -kBeta * lowErr / h;
                    const float L = (bound - dot(wr(), j.aw)) / j.kAxis;
                    const float next = std::max(j.lowImp + L, 0.0f);
                    apply_ang(j.aw * (next - j.lowImp));
                    j.lowImp = next;
                }
                {
                    const float bound = upErr > 0.0f ? upErr / h : kBeta * upErr / h;
                    const float L = (bound - dot(wr(), j.aw)) / j.kAxis;
                    const float next = std::min(j.upImp + L, 0.0f);
                    apply_ang(j.aw * (next - j.upImp));
                    j.upImp = next;
                }
            }
        } else if (j.type == JointType3D::Fixed || j.type == JointType3D::Slider) {
            const float gain = kBeta / h;
            for (int i = 0; i < 3; ++i) {
                const float k = (i == 0 ? j.k1 : (i == 1 ? j.k2 : j.kAxis));
                const float target = gain * j.fixBias[i];
                const float L = (target - wr()[i]) / k;
                j.aImp[i] += L;
                Vec3 axis{};
                axis[i] = L;
                apply_ang(axis);
            }
            if (j.type == JointType3D::Slider) solve_slider(j, A, B, h);
        } else if (j.type == JointType3D::Ball) {
            // Chains have no position pass for angles: the error of an angular limit goes through the velocity.
            if (j.twistOn) {
                const float c = j.twistCos;
                if (j.twistLower > -kPi) {
                    const float bound = -limit_bound(j.angle - j.twistLower, h, false) * c;
                    const float L = (bound - dot(wr(), j.twistU)) / j.twistK;
                    const float next = std::max(j.twistLowImp + L, 0.0f);
                    apply_ang(j.twistU * (next - j.twistLowImp));
                    j.twistLowImp = next;
                }
                if (j.twistUpper < kPi) {
                    const float bound = limit_bound(j.twistUpper - j.angle, h, false) * c;
                    const float L = (bound - dot(wr(), j.twistU)) / j.twistK;
                    const float next = std::min(j.twistUpImp + L, 0.0f);
                    apply_ang(j.twistU * (next - j.twistUpImp));
                    j.twistUpImp = next;
                }
            }
            if (j.swingOn) {
                const float bound = limit_bound(j.swingGap, h, false);
                const float L = (bound - dot(wr(), j.swingJ)) / j.swingK;
                const float next = std::min(j.swingImp + L, 0.0f);
                apply_ang(j.swingJ * (next - j.swingImp));
                j.swingImp = next;
            }
        } else if (j.type == JointType3D::Distance) {
            solve_distance(j, A, B, h);
        }
    }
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
    // The two directions across the rail, solved together.
    const Vec3 v = joint_velocity(j, A, B);
    const float e1 = dot(j.pBias, j.t1) - dot(v, j.t1), e2 = dot(j.pBias, j.t2) - dot(v, j.t2);
    const float det = j.kp11 * j.kp22 - j.kp12 * j.kp12;
    if (det > 1e-6f * j.kp11 * j.kp22) {  // relative: between heavy bodies every k is tiny
        const Vec3 P = j.t1 * ((j.kp22 * e1 - j.kp12 * e2) / det) + j.t2 * ((j.kp11 * e2 - j.kp12 * e1) / det);
        j.pImp += P;
        push_pair(j, A, B, P);
    }
    if (j.useMotor) {
        const float L = (j.motorSpeed - dot(joint_velocity(j, A, B), j.n)) / j.kLin;
        const float cap = j.maxTorque * h;
        const float next = clamp(j.motorImp + L, -cap, cap);
        push_pair(j, A, B, j.n * (next - j.motorImp));
        j.motorImp = next;
    } else {
        j.motorImp = 0.0f;
    }
    if (j.useLimits)
        solve_length_limits(j, A, B, h);
    else
        j.lowImp = j.upImp = 0.0f;
}

// lower <= translation <= upper along j.n (a slider's position, a distance joint's length).
void Physics3D::solve_length_limits(JointState& j, Body& A, Body* B, float h) {
    const bool chain = in_chain(A, B);
    {
        const float bound = -limit_bound(j.translation - j.lower, h, chain);
        const float L = (bound - dot(joint_velocity(j, A, B), j.n)) / j.kLin;
        const float next = std::max(j.lowImp + L, 0.0f);
        push_pair(j, A, B, j.n * (next - j.lowImp));
        j.lowImp = next;
    }
    {
        const float bound = limit_bound(j.upper - j.translation, h, chain);
        const float L = (bound - dot(joint_velocity(j, A, B), j.n)) / j.kLin;
        const float next = std::min(j.upImp + L, 0.0f);
        push_pair(j, A, B, j.n * (next - j.upImp));
        j.upImp = next;
    }
}

void Physics3D::solve_distance(JointState& j, Body& A, Body* B, float h) {
    if (j.spring) {
        if (j.hertz > 0.0f) {
            const float v = dot(joint_velocity(j, A, B), j.n);
            const float L =
                -j.soft.massScale / j.kLin * (v + j.soft.biasRate * j.lengthError) - j.soft.impulseScale * j.springImp;
            j.springImp += L;
            push_pair(j, A, B, j.n * L);
        }
    } else if (!j.useLimits) {  // a rigid rod
        const float L = (j.pBias.x - dot(joint_velocity(j, A, B), j.n)) / j.kLin;
        j.rodImp += L;
        push_pair(j, A, B, j.n * L);
    }
    if (j.useLimits) solve_length_limits(j, A, B, h);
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
        const Vec3 d = A.center + rA - (B ? B->center + rB : j.anchorB);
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
            jt->angle = j.type == JointType3D::Hinge ? degrees(j.angle) : 0.0f;
            jt->translation = j.type == JointType3D::Slider || j.type == JointType3D::Distance ? j.translation : 0.0f;
            jt->stalled = j.stallTime >= 0.25f;
            // The reference pose, saved with the scene. Only here, in a step: an editor that only looks changes nothing.
            if (j.record.size() == kRecord) {
                j.record[16] = j.type == JointType3D::Slider ? j.translation / j.slideScale : j.angle;
                jt->reference.assign(j.record.data(), j.record.size());
                jt->referenceBody = j.conn;
                j.seenRecord = jt->reference;  // (assigning equal contents is no change)
                j.seenBody = j.conn;
            }
        }
    }
}

}  // namespace fa::detail
