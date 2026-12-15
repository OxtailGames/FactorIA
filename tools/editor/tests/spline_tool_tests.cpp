// The spline tool's maths (spline_tool_model.h): hit priority, the drag, the edits of Spline.points (tangent handles, mode, insert that
// keeps the shape, remove, append). No window, renderer or ImGui: the projection is built here from the engine's own Mat4.
#include <algorithm>
#include <cmath>
#include <string>

#include "doctest.h"
#include "spline_tool_model.h"

using namespace fa;
using namespace fa::editor;

namespace {

ProjectFn ortho(float zoom = 10.0f) {
    return [zoom](Vec3 p) { return Vec2{400 + p.x * zoom, 300 - p.y * zoom}; };
}

SplineCurve curve_of(const Json& points, bool closed = false, bool twoD = false) {
    return build_spline_curve(spline_points_from_json(points, 4.0f), closed,
                              twoD ? SplineSpace::Space2D : SplineSpace::Space3D, Vec3{0, 1, 0});
}

Json pt(float x, float y, float z, const char* mode = nullptr) {
    Json j = Json::object();
    j["position"] = Json::array({x, y, z});
    if (mode) j["mode"] = mode;
    return j;
}

Json line_points(const char* mode = nullptr) {
    return Json::array({pt(0, 0, 0, mode), pt(10, 0, 0, mode), pt(20, 5, 0, mode), pt(30, 0, 0, mode)});
}

bool near_v(Vec3 a, Vec3 b, float eps = 1e-3f) { return length(a - b) < eps; }

// The largest distance between two curves sampled at the same fractions of their length.
double max_gap(const SplineCurve& a, const SplineCurve& b) {
    double gap = 0.0;
    for (int i = 0; i <= 100; ++i) {
        const SplineSample sa = spline_sample(a, a.length * i / 100.0), sb = spline_sample(b, b.length * i / 100.0);
        gap = std::max(gap, double(length(sa.position - sb.position)));
    }
    return gap;
}

}  // namespace

TEST_CASE("spline tool: a list with an entry that has no position is not editable") {
    CHECK(spline_points_editable(line_points(), 4.0f));
    Json bad = line_points();
    bad[1].erase("position");
    CHECK_FALSE(spline_points_editable(bad, 4.0f));
    CHECK_FALSE(spline_points_editable(Json::array({1, 2}), 4.0f));
    CHECK_FALSE(spline_points_editable(Json::object(), 4.0f));
}

TEST_CASE("spline tool: the effective handles of an open curve have no arriving handle at the start nor leaving one at "
          "the end") {
    const SplineCurve c = curve_of(line_points());
    const SplineHandles first = spline_effective_handles(c, 0), mid = spline_effective_handles(c, 1),
                        last = spline_effective_handles(c, 3);
    CHECK_FALSE(first.hasIn);
    CHECK(first.hasOut);
    CHECK(mid.hasIn);
    CHECK(mid.hasOut);
    CHECK(last.hasIn);
    CHECK_FALSE(last.hasOut);
    CHECK(mid.out.x > 0.0f);
    CHECK(mid.in.x < 0.0f);
    const SplineCurve closed = curve_of(line_points(), true);
    CHECK(spline_effective_handles(closed, 0).hasIn);
    CHECK(spline_effective_handles(closed, 3).hasOut);
}

TEST_CASE(
    "spline tool: a point wins over the curve under it, a tangent handle over the curve, and a miss hits nothing") {
    Json p = line_points();
    p[1]["mode"] = "bezier";
    p[1]["tangentIn"] = Json::array({-3, 0, 0});
    p[1]["tangentOut"] = Json::array({3, 0, 0});
    const SplineCurve c = curve_of(p);
    const SplinePolyline poly = spline_polyline(c);
    const ProjectFn project = ortho();
    const auto identity = [](Vec3 v) { return v; };
    const SplineScreen s = spline_screen_layout(c, poly, -1, identity, project);
    REQUIRE(s.points.size() == 4);
    REQUIRE(s.curve.size() >= 100);
    // A bezier point shows its two handles even when it is not selected.
    int shown = 0;
    for (const SplineScreen::Tangent& t : s.tangents) shown += t.point == 1;
    CHECK(shown == 2);

    SplineHit h = spline_hit(s, s.points[1] + Vec2{2, 1}, 7.0f);
    CHECK(h.kind == SplineHitKind::Point);
    CHECK(h.index == 1);
    h = spline_hit(s, project(Vec3{13, 0, 0}) + Vec2{1, 1}, 7.0f);
    CHECK(h.kind == SplineHitKind::TangentOut);
    CHECK(h.index == 1);
    h = spline_hit(s, project(Vec3{7, 0, 0}), 7.0f);
    CHECK(h.kind == SplineHitKind::TangentIn);
    // Between points 2 and 3 the curve is under the mouse: the hit carries the metres along it.
    const SplineSample mid = spline_sample(c, c.length * 0.8);
    h = spline_hit(s, project(mid.position) + Vec2{0, 2}, 7.0f);
    CHECK(h.kind == SplineHitKind::Curve);
    CHECK(h.distance == doctest::Approx(c.length * 0.8).epsilon(0.03));
    CHECK_FALSE(spline_hit(s, Vec2{20, 20}, 7.0f));
}

TEST_CASE("spline tool: a piece with an end behind the camera is neither drawn nor hit") {
    const SplineCurve c = curve_of(line_points());
    const SplinePolyline poly = spline_polyline(c);
    const auto identity = [](Vec3 v) { return v; };
    const SplineScreen s = spline_screen_layout(c, poly, -1, identity, ortho(), [](Vec3 v) { return v.x < 15.0f; });
    const Vec2 behind = ortho()(Vec3{25, 3, 0});
    CHECK_FALSE(spline_hit(s, behind, 5.0f));
    CHECK(spline_hit(s, ortho()(Vec3{5, 0, 0}), 5.0f).kind == SplineHitKind::Curve);
}

TEST_CASE("spline tool: dragging on a plane moves by the mouse's travel, along an axis by the screen distance, and 2D "
          "keeps z") {
    const ProjectFn project = ortho();
    Vec3 w = spline_drag_world(project, Vec3{1, 2, 3}, Vec3{1, 2, 3}, Vec3{4, 6, 3}, Vec3{}, Vec2{}, Vec2{}, false);
    CHECK(near_v(w, Vec3{4, 6, 3}));
    w = spline_drag_world(project, Vec3{1, 2, 3}, Vec3{1, 2, 3}, Vec3{4, 6, 9}, Vec3{}, Vec2{}, Vec2{}, true);
    CHECK(w.z == doctest::Approx(3.0f));
    const Vec2 a = project(Vec3{1, 2, 3});
    w = spline_drag_world(project, Vec3{1, 2, 3}, Vec3{}, Vec3{}, Vec3{1, 0, 0}, a, a + Vec2{50, 30}, false);
    CHECK(w.x == doctest::Approx(6.0f).epsilon(0.01));
    CHECK(w.y == doctest::Approx(2.0f));
}

TEST_CASE("spline tool: set_position writes the position and nothing else, and 2D points have two numbers") {
    Json p = line_points("corner");
    p[1]["roll"] = 12;
    const Json np = spline_set_position(p, 1, Vec3{11.5f, 2.0f, -3.0f}, false);
    CHECK(np[1]["position"] == Json::array({11.5, 2.0, -3.0}));
    CHECK(np[1]["roll"] == 12);
    CHECK(np[1]["mode"] == "corner");
    CHECK(p[1]["position"] == Json::array({10, 0, 0}));  // the input is never changed
    const Json flat =
        spline_set_position(Json::array({Json{{"position", Json::array({0, 0})}}}), 0, Vec3{1, 2, 9}, true);
    CHECK(flat[0]["position"].size() == 2);
}

TEST_CASE(
    "spline tool: dragging a tangent makes the point bezier and mirrors the other handle; Alt breaks the symmetry") {
    const Json p = line_points();
    const SplineCurve c = curve_of(p);
    const SplineHandles start = spline_effective_handles(c, 1);
    const Json np = spline_set_tangent(p, start, 1, true, Vec3{0, 4, 0}, false, false);
    CHECK(np[1]["mode"] == "bezier");
    const SplineCurve nc = curve_of(np);
    const SplineHandles now = spline_effective_handles(nc, 1);
    CHECK(near_v(now.out, Vec3{0, 4, 0}, 1e-3f));
    // The arriving handle is opposite, with the length it had.
    CHECK(near_v(now.in, normalize(Vec3{0, -4, 0}) * length(start.in), 1e-2f));

    const Json broken = spline_set_tangent(p, start, 1, true, Vec3{0, 4, 0}, true, false);
    const SplineHandles alone = spline_effective_handles(curve_of(broken), 1);
    CHECK(near_v(alone.in, start.in, 1e-2f));
    CHECK(near_v(alone.out, Vec3{0, 4, 0}, 1e-3f));

    // The first point of an open curve has no arriving handle: none is written.
    const Json first = spline_set_tangent(p, spline_effective_handles(c, 0), 0, true, Vec3{1, 1, 0}, false, false);
    CHECK(first[0]["mode"] == "bezier");
    CHECK_FALSE(first[0].contains("tangentIn"));
    CHECK(first[0].contains("tangentOut"));
}

TEST_CASE("spline tool: a mode change keeps the shape going to bezier and drops the handles leaving it") {
    const Json p = line_points();
    const SplineCurve c = curve_of(p);
    const Json bez = spline_set_mode(p, c, 1, SplineMode::Bezier, false);
    CHECK(bez[1]["mode"] == "bezier");
    CHECK(bez[1].contains("tangentOut"));
    CHECK(max_gap(c, curve_of(bez)) < 0.05);
    const Json smooth = spline_set_mode(bez, curve_of(bez), 1, SplineMode::Smooth, false);
    CHECK_FALSE(smooth[1].contains("tangentIn"));
    CHECK_FALSE(smooth[1].contains("tangentOut"));
    CHECK_FALSE(smooth[1].contains("mode"));
    const Json corner = spline_set_mode(bez, curve_of(bez), 1, SplineMode::Corner, false);
    CHECK(corner[1]["mode"] == "corner");
    CHECK_FALSE(corner[1].contains("tangentOut"));
    CHECK(spline_next_mode(SplineMode::Smooth) == SplineMode::Bezier);
    CHECK(spline_next_mode(SplineMode::Bezier) == SplineMode::Corner);
    CHECK(spline_next_mode(SplineMode::Corner) == SplineMode::Smooth);
}

TEST_CASE("spline tool: inserting between corners gives a corner and the curve does not change") {
    const Json p = line_points("corner");
    const SplineCurve c = curve_of(p);
    int idx = -1;
    const Json np = spline_insert_at(p, c, 5.0, false, &idx);
    REQUIRE(np.size() == 5);
    CHECK(idx == 1);
    CHECK(np[1]["mode"] == "corner");
    CHECK(max_gap(c, curve_of(np)) < 1e-3);
}

TEST_CASE("spline tool: inserting on a bezier span splits it exactly") {
    Json p = line_points("bezier");
    p[0]["tangentOut"] = Json::array({3, 3, 0});
    p[1]["tangentIn"] = Json::array({-3, 2, 0});
    p[1]["tangentOut"] = Json::array({3, -2, 0});
    p[2]["tangentIn"] = Json::array({-3, 0, 0});
    p[2]["tangentOut"] = Json::array({3, 0, 0});
    p[3]["tangentIn"] = Json::array({-3, 3, 0});
    const SplineCurve c = curve_of(p);
    for (const double d : {2.0, 9.0, 15.0, 25.0}) {
        int idx = -1;
        const Json np = spline_insert_at(p, c, d, false, &idx);
        REQUIRE(np.size() == 5);
        CHECK(idx >= 1);
        CHECK(idx <= 3);
        CHECK(np[std::size_t(idx)]["mode"] == "bezier");
        CHECK(max_gap(c, curve_of(np)) < 0.02);
    }
}

TEST_CASE(
    "spline tool: inserting next to a corner splits the span exactly, so the corner neighbour becomes a bezier point") {
    Json p = line_points();
    p[1]["mode"] = "corner";  // corner next to smooth points: the span between 1 and 2 is a curve, not a straight line
    const SplineCurve c = curve_of(p);
    int idx = -1;
    const Json np = spline_insert_at(p, c, c.spans[1].dist0 + c.spans[1].length * 0.5, false, &idx);
    REQUIRE(np.size() == 5);
    CHECK(idx == 2);
    CHECK(np[2]["mode"] == "bezier");
    // a corner cannot hold the handle the split gives it, so keeping its mode would change the curve: it becomes bezier (a bezier point
    // keeps a sharp turn when its two handles do not line up, and the written handle on its far side is the one it drew before)
    CHECK(np[1]["mode"] == "bezier");
    CHECK(np[3]["mode"] == "bezier");
    CHECK(max_gap(c, curve_of(np)) < 0.05);
}

TEST_CASE("spline tool: the picked point belongs to one spline entity") {
    int selected = 3;
    std::string owner;
    spline_select_owner(selected, owner, "a");
    CHECK(selected == -1);  // nobody owned it: a stale index is dropped
    CHECK(owner == "a");
    selected = 2;
    spline_select_owner(selected, owner, "a");
    CHECK(selected == 2);  // the same entity keeps its pick
    spline_select_owner(selected, owner, "b");
    CHECK(selected == -1);  // another entity does not inherit the index
    CHECK(owner == "b");
    selected = 1;
    spline_select_owner(selected, owner, "a");
    CHECK(selected == -1);  // and going back does not bring it back
}

TEST_CASE("spline tool: the warning for a spline the tool cannot edit says how the gizmos come back") {
    const std::string t = spline_not_editable_text();
    CHECK(t.find("Inspector") != std::string::npos);
    CHECK(t.find(std::to_string(kSplineMaxPoints)) != std::string::npos);
    CHECK(t.find("transform gizmos stay off") != std::string::npos);
    CHECK(t.find("press P") !=
          std::string::npos);  // what Editor::spline_tool_keys does: P turns the viewport editing off
    CHECK(t.find("W / E / R / Q") != std::string::npos);
}

TEST_CASE("spline tool: inserting on a smooth curve puts the point on the curve") {
    const Json p = line_points();
    const SplineCurve c = curve_of(p);
    const double d = c.length * 0.4;
    int idx = -1;
    const Json np = spline_insert_at(p, c, d, false, &idx);
    REQUIRE(np.size() == 5);
    const SplinePoint at = spline_points_from_json(np, 4.0f)[std::size_t(idx)];
    CHECK(length(at.position - spline_sample(c, d).position) < 0.01f);
    CHECK(max_gap(c, curve_of(np)) < 0.6);  // the neighbouring spans refit a little
}

TEST_CASE("spline tool: the last span of a closed curve appends its point at the end; roll is kept, a width only when "
          "a neighbour has one") {
    Json p = line_points();
    p[3]["roll"] = 20;
    p[3]["width"] = 8;
    const SplineCurve c = curve_of(p, true);
    int idx = -1;
    const Json np = spline_insert_at(p, c, c.length - 1.0, false, &idx);
    REQUIRE(np.size() == 5);
    CHECK(idx == 4);
    CHECK(np[4].contains("roll"));
    CHECK(np[4].contains("width"));
    int idx2 = -1;
    const Json plain = spline_insert_at(line_points(), curve_of(line_points()), 4.0, false, &idx2);
    CHECK_FALSE(plain[std::size_t(idx2)].contains("width"));
}

TEST_CASE("spline tool: remove keeps at least two points, append stops at the cap") {
    const Json p = line_points();
    const Json np = spline_remove_point(p, 1);
    CHECK(np.size() == 3);
    CHECK(np[1]["position"] == p[2]["position"]);
    const Json two = Json::array({pt(0, 0, 0), pt(1, 0, 0)});
    CHECK(spline_remove_point(two, 0) == two);
    CHECK(spline_remove_point(p, 9) == p);

    const Json more = spline_append_point(p, Vec3{40, 1, 0}, false);
    REQUIRE(more.size() == 5);
    CHECK(more[4]["position"] == Json::array({40, 1, 0}));
    const Json more2d = spline_append_point(Json::array({pt(0, 0, 0), pt(1, 0, 0)}), Vec3{2, 3, 5}, true);
    CHECK(more2d[2]["position"].size() == 2);
    Json full = Json::array();
    for (int i = 0; i < kSplineMaxPoints; ++i) full.push_back(pt(float(i), 0, 0));
    CHECK(spline_append_point(full, Vec3{}, false).size() == std::size_t(kSplineMaxPoints));
}
