// The geometry of the 3D joint overlay of the viewport (docs/EDITOR.md, "3D joints"), without widgets: the points of a
// hinge's arc, a ball's cone and twist fan, a slider's rail and a distance joint's lengths, from the frames
// Physics::joint_frame3d gives, and what a drag of a handle makes of the mouse. Angles in degrees.
#pragma once

#include <functional>
#include <vector>

#include "fa/core/math.h"
#include "fa/physics/physics.h"

namespace fa::editor {

using JointFrame = Physics::JointFrame3D;

// The point at `deg` of the circle of `radius` around `axis` through `center`, 0 in the direction of `zero`.
Vec3 joint_arc_point(Vec3 center, Vec3 axis, Vec3 zero, float deg, float radius);
// The arc from `fromDeg` to `toDeg` (both ends included, a point every 5 degrees at most, one turn at most).
std::vector<Vec3> joint_arc(Vec3 center, Vec3 axis, Vec3 zero, float fromDeg, float toDeg, float radius);

// The swing a ball allows at `phiDeg` around its cone (0: a rotation about swing1, 90: about swing2), for limits l1 and
// l2 about those two: the solver's ellipse.
float joint_cone_opening(float l1, float l2, float phiDeg);
// The unit direction of the cone's rim at `phiDeg`.
Vec3 joint_cone_direction(const JointFrame& f, float phiDeg);
// The closed rim of the cone at `radius` from the pivot (`count` points). Empty when both swings are free.
std::vector<Vec3> joint_cone_rim(const JointFrame& f, float radius, int count = 64);
// Where a twist of 0 points now: `zero` swung with the axis (the shortest turn from referenceAxis to axis).
Vec3 joint_twist_zero(const JointFrame& f);

// The point of a slider's rail at `t` meters from its zero.
Vec3 joint_rail_point(const JointFrame& f, float t);
// The two ends of the drawn rail: the stops with limits, else `half` to each side of the present position.
std::vector<Vec3> joint_rail(const JointFrame& f, float half);
// The point at `length` meters from the connected anchor towards this body's anchor (down when the two coincide).
Vec3 joint_distance_point(const JointFrame& f, float length);

// Where a sixDof joint is along its translation `axis` (0..2), in meters from the connected anchor.
float joint_sixdof_position(const JointFrame& f, int axis);
// What is drawn of one of a sixDof joint's six degrees of freedom: for a translation (0..2) the two ends of its rail,
// the stops when limited, else two radii to each side of the present position; for a rotation (3..5) its arc about the
// joint's axis, between the limits or a whole turn. Empty when it is locked. The arcs of X, Y and Z have radii of
// their own (joint_sixdof_radius), so that they do not lie on each other.
std::vector<Vec3> joint_sixdof_line(const JointFrame& f, int dof, float radius);
float joint_sixdof_radius(int axis, float radius);
// The point the arc of rotation `axis` turns around, and the direction its angle 0 points in.
Vec3 joint_sixdof_center(const JointFrame& f, int axis);
Vec3 joint_sixdof_zero(const JointFrame& f, int axis);
// The axis that arc turns about: the present one for a twist about Z, else the connected body's.
Vec3 joint_sixdof_about(const JointFrame& f, int axis);

enum class JointHandle { Anchor, ConnectedAnchor, Lower, Upper, Swing1, Swing2 };
const char* joint_handle_name(JointHandle h);
struct JointHandlePoint {
    JointHandle handle = JointHandle::Anchor;
    Vec3 world;
};
// The draggable points of a joint drawn with arcs of `radius`. `ownConnected`: connectedAnchor is its own field (a
// distance joint, or autoAnchor off), else the other end follows `anchor` and has no handle. `ownSwing2`: swingLimit2
// is set (not 0). Later handles win where two overlap.
std::vector<JointHandlePoint> joint_handles(const JointFrame& f, float radius, bool ownConnected, bool ownSwing2);

// The angle of the circle (joint_arc_point) that projects closest to `mouse`, searched half a turn to each side of
// `around`; of two that project equally close (a circle seen edge-on) the one nearest `around`.
float joint_nearest_angle(const std::function<Vec2(Vec3)>& project, Vec3 center, Vec3 axis, Vec3 zero, float radius,
                          Vec2 mouse, float around);

// The values a drag of a limit handle writes: `start` moved by `delta`, snapped to `step` (0: not), and kept on its side
// of the other limit (lower <= upper).
float joint_dragged_limit(JointHandle h, float start, float delta, float other, float step);
// The same for a cone's opening: the size of start + delta, snapped, within [least, 179] (180 would free the swing).
float joint_dragged_swing(float start, float delta, float step, float least);

}  // namespace fa::editor
