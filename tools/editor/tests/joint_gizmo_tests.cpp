// The geometry of the 3D joint overlay (joint_gizmo_model.h): the hinge's arc, the ball's cone and twist zero, the
// slider's rail, the distance joint's lengths, the handles and what a drag makes of the mouse. No window or ImGui.
#include <cmath>
#include <limits>
#include <string>

#include "doctest.h"
#include "joint_gizmo_model.h"

using namespace fa;
using namespace fa::editor;

namespace {

bool near_p(Vec3 a, Vec3 b, float eps = 1e-3f) { return length(a - b) < eps; }

JointFrame frame_of(JointType3D type) {
    JointFrame f;
    f.type = type;
    f.axis = f.referenceAxis = Vec3{0, 0, 1};
    f.zero = f.swing1 = Vec3{1, 0, 0};
    f.swing2 = Vec3{0, 1, 0};
    return f;
}

std::string names(const std::vector<JointHandlePoint>& handles) {
    std::string out;
    for (const JointHandlePoint& h : handles) out += std::string(joint_handle_name(h.handle)) + " ";
    return out;
}

}  // namespace

TEST_CASE("joint gizmo: an arc goes from one limit to the other, one turn at most") {
    const auto arc = joint_arc({1, 0, 0}, {0, 0, 1}, {1, 0, 0}, -90.0f, 90.0f, 2.0f);
    REQUIRE(arc.size() == 37);  // a point every 5 degrees
    CHECK(near_p(arc.front(), {1, -2, 0}));
    CHECK(near_p(arc[18], {3, 0, 0}));
    CHECK(near_p(arc.back(), {1, 2, 0}));
    CHECK(joint_arc({}, {0, 0, 1}, {1, 0, 0}, 0.0f, 1e9f, 1.0f).size() == 73);
    CHECK(joint_arc({}, {0, 0, 1}, {1, 0, 0}, 0.0f, std::numeric_limits<float>::quiet_NaN(), 1.0f).size() == 2);
}

TEST_CASE("joint gizmo: a ball's cone is the ellipse of its two swing limits") {
    for (float phi : {0.0f, 37.0f, 90.0f, 200.0f})
        CHECK(joint_cone_opening(30.0f, 30.0f, phi) == doctest::Approx(30.0f));
    CHECK(joint_cone_opening(40.0f, 20.0f, 0.0f) == doctest::Approx(40.0f));
    CHECK(joint_cone_opening(40.0f, 20.0f, 90.0f) == doctest::Approx(20.0f));
    CHECK(joint_cone_opening(40.0f, 0.0f, 0.0f) == doctest::Approx(40.0f));  // flat: no division by zero

    JointFrame f = frame_of(JointType3D::Ball);
    f.connectedAnchor = {0, 5, 0};
    f.swingLimit1 = 40.0f;
    f.swingLimit2 = 20.0f;
    CHECK(near_p(joint_cone_direction(f, 0.0f), {0, -std::sin(radians(40.0f)), std::cos(radians(40.0f))}));
    CHECK(near_p(joint_cone_direction(f, 90.0f), {std::sin(radians(20.0f)), 0, std::cos(radians(20.0f))}));
    const auto rim = joint_cone_rim(f, 2.0f);
    REQUIRE(rim.size() == 64);
    for (const Vec3& p : rim) CHECK(length(p - f.connectedAnchor) == doctest::Approx(2.0f));
    f.swingLimit1 = f.swingLimit2 = 180.0f;
    CHECK(joint_cone_rim(f, 2.0f).empty());
}

TEST_CASE("joint gizmo: the twist's zero swings with the axis; a rail has its stops; a distance its lengths") {
    JointFrame f = frame_of(JointType3D::Ball);
    CHECK(near_p(joint_twist_zero(f), {1, 0, 0}));
    f.axis = {1, 0, 0};
    CHECK(near_p(joint_twist_zero(f), {0, 0, -1}));

    JointFrame s = frame_of(JointType3D::Slider);
    s.referenceAxis = {1, 0, 0};
    s.connectedAnchor = {0, 1, 0};
    s.useLimits = true;
    s.lower = -1.0f;
    s.upper = 2.0f;
    s.translation = 0.5f;
    auto rail = joint_rail(s, 1.0f);
    REQUIRE(rail.size() == 2);
    CHECK(near_p(rail[0], {-1, 1, 0}));
    CHECK(near_p(rail[1], {2, 1, 0}));
    s.useLimits = false;
    rail = joint_rail(s, 1.0f);
    CHECK(near_p(rail[0], {-0.5f, 1, 0}));
    CHECK(near_p(rail[1], {1.5f, 1, 0}));

    JointFrame d = frame_of(JointType3D::Distance);
    d.anchor = {0, -3, 0};
    CHECK(near_p(joint_distance_point(d, 2.0f), {0, -2, 0}));
    d.anchor = {0, 0, 0};
    CHECK(near_p(joint_distance_point(d, 2.0f), {0, -2, 0}));  // nothing between the ends: downwards
}

TEST_CASE("joint gizmo: the handles each joint offers") {
    JointFrame h = frame_of(JointType3D::Hinge);
    CHECK(names(joint_handles(h, 1.0f, false, false)) == "anchor ");
    h.useLimits = true;
    h.lower = -90.0f;
    h.upper = 90.0f;
    const auto hinge = joint_handles(h, 2.0f, true, false);
    REQUIRE(names(hinge) == "connectedAnchor anchor lower upper ");
    CHECK(near_p(hinge[2].world, {0, -2, 0}));
    CHECK(near_p(hinge[3].world, {0, 2, 0}));

    JointFrame b = frame_of(JointType3D::Ball);
    CHECK(names(joint_handles(b, 1.0f, false, true)) == "anchor ");  // free swings have no rim to drag
    b.swingLimit1 = b.swingLimit2 = 30.0f;
    CHECK(names(joint_handles(b, 1.0f, false, false)) == "anchor swing ");
    CHECK(names(joint_handles(b, 1.0f, false, true)) == "anchor swing swing2 ");
}

TEST_CASE("joint gizmo: a drag reads the angle on the circle, also seen edge-on") {
    const auto down_z = [](Vec3 p) { return Vec2{400 + p.x * 100, 300 - p.y * 100}; };
    CHECK(joint_nearest_angle(down_z, {}, {0, 0, 1}, {1, 0, 0}, 1.0f, {400, 200}, 80.0f) == doctest::Approx(90.0f));
    // The circle about y is a line in this view: +30 and -30 degrees project to one point, the nearest one wins.
    const Vec2 at{400 + 100 * std::cos(radians(30.0f)), 300};
    CHECK(joint_nearest_angle(down_z, {}, {0, 1, 0}, {1, 0, 0}, 1.0f, at, 20.0f) == doctest::Approx(30.0f));
    CHECK(joint_nearest_angle(down_z, {}, {0, 1, 0}, {1, 0, 0}, 1.0f, at, -20.0f) == doctest::Approx(-30.0f));
}

TEST_CASE("joint gizmo: a dragged limit stays on its side, a dragged cone stays a cone") {
    CHECK(joint_dragged_limit(JointHandle::Lower, -45.0f, 100.0f, 45.0f, 0.0f) == doctest::Approx(45.0f));
    CHECK(joint_dragged_limit(JointHandle::Upper, 45.0f, -200.0f, -45.0f, 0.0f) == doctest::Approx(-45.0f));
    CHECK(joint_dragged_limit(JointHandle::Upper, 45.0f, 10.0f, -45.0f, 15.0f) == doctest::Approx(60.0f));
    CHECK(joint_dragged_swing(30.0f, -50.0f, 0.0f, 0.0f) == doctest::Approx(20.0f));  // past the axis: the same cone
    CHECK(joint_dragged_swing(30.0f, -30.0f, 0.0f, 1.0f) == doctest::Approx(1.0f));
    CHECK(joint_dragged_swing(170.0f, 6.0f, 15.0f, 0.0f) == doctest::Approx(179.0f));
}

TEST_CASE("joint gizmo: a sixDof draws a rail or an arc for each degree of freedom that is not locked") {
    JointFrame f = frame_of(JointType3D::SixDof);
    f.axes = {Vec3{1, 0, 0}, Vec3{0, 1, 0}, Vec3{0, 0, 1}};
    for (int i = 0; i < 6; ++i) CHECK(joint_sixdof_line(f, i, 1.0f).empty());  // all locked

    f.motion = {JointMotion3D::Limited, JointMotion3D::Free,    JointMotion3D::Locked,
                JointMotion3D::Limited, JointMotion3D::Locked, JointMotion3D::Free};
    f.dofLower = {-1.0f, 0.0f, 0.0f, -30.0f, 0.0f, 0.0f};
    f.dofUpper = {2.0f, 0.0f, 0.0f, 90.0f, 0.0f, 0.0f};
    f.anchor = {0.5f, 0.25f, 0.0f};
    const auto stops = joint_sixdof_line(f, 0, 1.0f);
    REQUIRE(stops.size() == 2);
    CHECK(near_p(stops[0], {-1, 0, 0}));
    CHECK(near_p(stops[1], {2, 0, 0}));
    const auto free = joint_sixdof_line(f, 1, 1.0f);  // two radii to each side of where it is
    REQUIRE(free.size() == 2);
    CHECK(near_p(free[0], {0, -1.75f, 0}));
    CHECK(near_p(free[1], {0, 2.25f, 0}));
    CHECK(joint_sixdof_line(f, 2, 1.0f).empty());
    const auto swing = joint_sixdof_line(f, 3, 1.0f);  // about X, from where Z was
    REQUIRE(swing.size() == 25);
    CHECK(near_p(swing.front(), {0, 0.5f, 0.8660254f}));
    CHECK(near_p(swing.back(), {0, -1, 0}));
    CHECK(joint_sixdof_line(f, 4, 1.0f).empty());
    const auto twist = joint_sixdof_line(f, 5, 1.0f);  // about Z, at this body's anchor, a whole turn
    REQUIRE(twist.size() == 73);
    CHECK(near_p(twist.front(), f.anchor + Vec3{0.6f, 0, 0}));
    CHECK(near_p(twist.back(), twist.front()));
    // No limit handles: only the two anchors.
    CHECK(names(joint_handles(f, 1.0f, true, true)) == "connectedAnchor anchor ");
}
