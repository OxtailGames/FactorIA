#include "joint_gizmo_model.h"

#include <algorithm>
#include <cmath>

#include "gizmo_model.h"

namespace fa::editor {

namespace {
constexpr float kConeWidest = 179.0f;  // degrees: the widest swing that is still a cone
}

Vec3 joint_arc_point(Vec3 center, Vec3 axis, Vec3 zero, float deg, float radius) {
    return center + Quat::axis_angle_deg(axis, deg).rotate(zero) * radius;
}

std::vector<Vec3> joint_arc(Vec3 center, Vec3 axis, Vec3 zero, float fromDeg, float toDeg, float radius) {
    const float span = std::isfinite(toDeg - fromDeg) ? clamp(toDeg - fromDeg, -360.0f, 360.0f) : 0.0f;
    const float from = std::isfinite(fromDeg) ? std::fmod(fromDeg, 360.0f) : 0.0f;
    const int steps = std::max(1, static_cast<int>(std::ceil(std::fabs(span) / 5.0f)));
    std::vector<Vec3> out;
    out.reserve(static_cast<std::size_t>(steps) + 1);
    for (int i = 0; i <= steps; ++i)
        out.push_back(joint_arc_point(center, axis, zero,
                                      from + span * static_cast<float>(i) / static_cast<float>(steps), radius));
    return out;
}

float joint_cone_opening(float l1, float l2, float phiDeg) {
    l1 = std::max(l1, 0.0f);
    l2 = std::max(l2, 0.0f);
    const float cs = std::cos(radians(phiDeg)), sn = std::sin(radians(phiDeg));
    const float den = std::sqrt((l2 * cs) * (l2 * cs) + (l1 * sn) * (l1 * sn));
    // Both zero in the direction asked for: the ellipse is flat there, so it opens as far as the other limit allows.
    if (den < 1e-6f) return std::fabs(cs) > std::fabs(sn) ? l1 : l2;
    return l1 * l2 / den;
}

Vec3 joint_cone_direction(const JointFrame& f, float phiDeg) {
    const Vec3 about = f.swing1 * std::cos(radians(phiDeg)) + f.swing2 * std::sin(radians(phiDeg));
    const float open = joint_cone_opening(f.swingLimit1, f.swingLimit2, phiDeg);
    return Quat::axis_angle_deg(about, open).rotate(f.referenceAxis);
}

std::vector<Vec3> joint_cone_rim(const JointFrame& f, float radius, int count) {
    std::vector<Vec3> out;
    if (!(f.swingLimit1 < 180.0f) && !(f.swingLimit2 < 180.0f)) return out;
    for (int i = 0; i < count; ++i) {
        const float phi = 360.0f * static_cast<float>(i) / static_cast<float>(count);
        out.push_back(f.connectedAnchor + joint_cone_direction(f, phi) * radius);
    }
    return out;
}

Vec3 joint_twist_zero(const JointFrame& f) {
    const Vec3 c = cross(f.referenceAxis, f.axis);
    const float s = length(c);
    if (s < 1e-6f) return f.zero;  // not swung (or turned right over, where no turn is the shortest)
    return Quat::axis_angle_deg(c / s, degrees(std::atan2(s, dot(f.referenceAxis, f.axis)))).rotate(f.zero);
}

Vec3 joint_rail_point(const JointFrame& f, float t) { return f.connectedAnchor + f.referenceAxis * t; }

std::vector<Vec3> joint_rail(const JointFrame& f, float half) {
    if (f.useLimits) return {joint_rail_point(f, f.lower), joint_rail_point(f, f.upper)};
    return {joint_rail_point(f, f.translation - half), joint_rail_point(f, f.translation + half)};
}

Vec3 joint_distance_point(const JointFrame& f, float len) {
    const Vec3 d = f.anchor - f.connectedAnchor;
    const float l = length(d);
    return f.connectedAnchor + (l > 1e-5f ? d / l : Vec3{0, -1, 0}) * len;
}

float joint_sixdof_position(const JointFrame& f, int axis) {
    return dot(f.anchor - f.connectedAnchor, f.axes[static_cast<std::size_t>(axis)]);
}

float joint_sixdof_radius(int axis, float radius) { return radius * (1.0f - 0.2f * static_cast<float>(axis)); }

// Z is drawn as a ball's twist when it is measured as one: at this body's anchor, about the axis as it is now.
Vec3 joint_sixdof_center(const JointFrame& f, int axis) {
    return axis == 2 && f.twistAxis == 2 ? f.anchor : f.connectedAnchor;
}

Vec3 joint_sixdof_about(const JointFrame& f, int axis) {
    return axis == 2 && f.twistAxis == 2 ? f.axis : f.axes[static_cast<std::size_t>(axis)];
}

// An arc about X or Y starts where Z was, so it shows where Z may swing; one about Z starts at X.
Vec3 joint_sixdof_zero(const JointFrame& f, int axis) {
    if (axis != 2) return f.axes[2];
    if (f.twistAxis != 2) return f.axes[0];
    JointFrame twist = f;
    twist.referenceAxis = f.axes[2];
    twist.zero = f.axes[0];
    return joint_twist_zero(twist);
}

std::vector<Vec3> joint_sixdof_line(const JointFrame& f, int dof, float radius) {
    const std::size_t i = static_cast<std::size_t>(dof);
    const JointMotion3D motion = f.motion[i];
    if (motion == JointMotion3D::Locked) return {};
    const bool limited = motion == JointMotion3D::Limited;
    if (dof < 3) {
        const float at = joint_sixdof_position(f, dof);
        const float lower = limited ? f.dofLower[i] : at - radius * 2.0f;
        const float upper = limited ? f.dofUpper[i] : at + radius * 2.0f;
        return {f.connectedAnchor + f.axes[i] * lower, f.connectedAnchor + f.axes[i] * upper};
    }
    const int axis = dof - 3;
    return joint_arc(joint_sixdof_center(f, axis), joint_sixdof_about(f, axis), joint_sixdof_zero(f, axis),
                     limited ? f.dofLower[i] : 0.0f, limited ? f.dofUpper[i] : 360.0f,
                     joint_sixdof_radius(axis, radius));
}

const char* joint_handle_name(JointHandle h) {
    switch (h) {
        case JointHandle::Anchor: return "anchor";
        case JointHandle::ConnectedAnchor: return "connectedAnchor";
        case JointHandle::Lower: return "lower";
        case JointHandle::Upper: return "upper";
        case JointHandle::Swing1: return "swing";
        case JointHandle::Swing2: return "swing2";
    }
    return "";
}

std::vector<JointHandlePoint> joint_handles(const JointFrame& f, float radius, bool ownConnected, bool ownSwing2) {
    std::vector<JointHandlePoint> out;
    if (ownConnected) out.push_back({JointHandle::ConnectedAnchor, f.connectedAnchor});
    out.push_back({JointHandle::Anchor, f.anchor});
    if (f.type == JointType3D::Hinge && f.useLimits) {
        for (const auto& [h, deg] : {std::pair{JointHandle::Lower, f.lower}, std::pair{JointHandle::Upper, f.upper}})
            out.push_back({h, joint_arc_point(f.connectedAnchor, f.referenceAxis, f.zero, deg, radius)});
    } else if (f.type == JointType3D::Slider && f.useLimits) {
        out.push_back({JointHandle::Lower, joint_rail_point(f, f.lower)});
        out.push_back({JointHandle::Upper, joint_rail_point(f, f.upper)});
    } else if (f.type == JointType3D::Ball) {
        if (f.swingLimit1 < 180.0f)
            out.push_back({JointHandle::Swing1, f.connectedAnchor + joint_cone_direction(f, 0.0f) * radius});
        if (ownSwing2 && f.swingLimit2 < 180.0f)
            out.push_back({JointHandle::Swing2, f.connectedAnchor + joint_cone_direction(f, 90.0f) * radius});
    }
    return out;
}

float joint_nearest_angle(const std::function<Vec2(Vec3)>& project, Vec3 center, Vec3 axis, Vec3 zero, float radius,
                          Vec2 mouse, float around) {
    float best = around, bestCost = 0.0f;
    // Every quarter degree; the small second term decides between two points that project to the same place.
    for (int i = -720; i <= 720; ++i) {
        const float deg = around + 0.25f * static_cast<float>(i);
        const Vec2 p = project(joint_arc_point(center, axis, zero, deg, radius));
        const float dx = p.x - mouse.x, dy = p.y - mouse.y;
        const float cost = std::sqrt(dx * dx + dy * dy) + 0.002f * std::fabs(deg - around);
        if (i == -720 || cost < bestCost) {
            best = deg;
            bestCost = cost;
        }
    }
    return best;
}

float joint_dragged_limit(JointHandle h, float start, float delta, float other, float step) {
    const float v = snap_to(start + delta, step);
    return h == JointHandle::Lower ? std::min(v, other) : std::max(v, other);
}

float joint_dragged_swing(float start, float delta, float step, float least) {
    return clamp(snap_to(std::fabs(wrap_deg(start + delta)), step), least, kConeWidest);
}

}  // namespace fa::editor
