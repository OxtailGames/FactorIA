// The math behind the spline tool (Panels > Spline tool): what the curve looks like on screen, which point, handle or piece of the curve
// the mouse is over, what a drag does to a point or a tangent handle, and the edits of the `Spline.points` list (insert a point that
// keeps the shape, remove one, change its mode, extend the end). No ImGui, renderer or window: the same projection function as the
// transform gizmos (gizmo_model.h) maps local points to panel pixels, so an orthographic 2D camera and a perspective 3D camera share the
// code. spline_tool.cpp draws and calls these; spline_tool_tests.cpp covers them. Screen coordinates are the viewport panel's pixels,
// y down. Every edit takes the Json of `Spline.points` and returns the new one (the old one is never changed), so the tool writes it
// with ONE scene.set_component and a drag can be recomputed from its start on every frame.
#pragma once

#include <cstddef>
#include <functional>
#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/math.h"
#include "fa/scene/spline.h"
#include "gizmo_model.h"

namespace fa::editor {

// A spline keeps at least this many points: below it the curve has no length, so a Delete that would go under it is refused.
constexpr std::size_t kSplineToolMinPoints = 2;

// True when every entry of `points` is a usable point (an object with a position): entry i is then point i of the parsed list, which is
// what the tool relies on. A list with a broken entry is left to the Inspector.
bool spline_points_editable(const Json& points, float defaultWidth);

// The picked point index belongs to one spline entity (`owner`, its id): for any other entity (`id`) it is dropped (-1) and the owner
// becomes `id`, so the index of one spline is never applied to another. The same entity keeps its pick.
void spline_select_owner(int& selected, std::string& owner, const std::string& id);

// What the panel and the viewport say about a Spline whose `points` the tool cannot edit (spline_points_editable is false). The tool is
// still on for that entity, so the transform gizmos stay off: the text says how to get them back (P, or W / E / R / Q, as spline_tool_keys does).
std::string spline_not_editable_text();

// The handles of point `i` as the curve draws them, as offsets from the point in the entity's local space. A smooth or corner point has
// handles too (the ones its mode computes); dragging one turns the point into a bezier point with exactly these handles first. An open
// curve has no arriving handle at the first point and no leaving one at the last.
struct SplineHandles {
    bool hasIn = false, hasOut = false;
    Vec3 in{}, out{};
};
SplineHandles spline_effective_handles(const SplineCurve& curve, std::size_t i);

// The curve as a polyline in local space for drawing and hit tests: `pieces` pieces of equal length (the width of each vertex and the
// frame's `right` come with it). A closed curve does not repeat its first vertex: the closing piece runs from the last to the first.
struct SplinePolyline {
    std::vector<Vec3> pos, right;
    std::vector<float> width;
    std::vector<double> distance;  // metres along the curve of each vertex
    bool closed = false;
    double length = 0.0;
};
SplinePolyline spline_polyline(const SplineCurve& curve, int pieces = 200);

// Where everything is on screen. `visible` (optional) says whether a world point can be drawn (false: behind the camera); a piece with
// an end that is not visible is neither drawn nor hit.
struct SplineScreen {
    std::vector<Vec2> curve;
    std::vector<char> curveOk;
    std::vector<double> curveDistance;
    bool closed = false;
    double length = 0.0;
    std::vector<Vec2> points;
    std::vector<char> pointOk;
    struct Tangent {
        int point = 0;
        bool out = false;
        Vec2 at{};
        bool ok = true;
    };
    std::vector<Tangent> tangents;  // the handles shown: the selected point's and every bezier point's
};
// `selected` is the selected point (-1: none). `toWorld` maps a local position to world space (the entity's matrix); the projection
// takes world points.
SplineScreen spline_screen_layout(const SplineCurve& curve, const SplinePolyline& poly, int selected,
                                  const std::function<Vec3(Vec3)>& toWorld, const ProjectFn& project,
                                  const std::function<bool(Vec3)>& visible = nullptr);

enum class SplineHitKind { None, Point, TangentIn, TangentOut, Curve };
struct SplineHit {
    SplineHitKind kind = SplineHitKind::None;
    int index = -1;  // Point, TangentIn, TangentOut: the point; Curve: the polyline piece
    float t = 0.0f;  // Curve: where on that piece, 0..1
    float distancePx = 0.0f;
    double distance = 0.0;  // Curve: metres along the curve of the hit
    explicit operator bool() const { return kind != SplineHitKind::None; }
};
// What is under `mouse` within `tolPx`: the nearest point or tangent handle (a point wins a tie), else the nearest piece of the curve.
SplineHit spline_hit(const SplineScreen& s, Vec2 mouse, float tolPx);
// The same for the curve alone, from a polyline already in panel pixels (the viewport's picking of a spline entity).
SplineHit spline_curve_hit(const std::vector<Vec2>& curve, const std::vector<char>& ok,
                           const std::vector<double>& distance, bool closed, double length, Vec2 mouse, float tolPx);

// ---------------------------------------------------------------------------------------------------------------- drag
// Where a dragged handle goes, in WORLD space. `axisDir` zero: it slides on a plane (the mouse's point on it now, `planeNow`, minus
// where it was at the press, `planeStart`; 2D keeps the handle's z). A unit `axisDir`: it moves along that world direction by what the
// mouse covered on screen.
Vec3 spline_drag_world(const ProjectFn& project, Vec3 startWorld, Vec3 planeStart, Vec3 planeNow, Vec3 axisDir,
                       Vec2 mouseStart, Vec2 mouseNow, bool twoD);

// ----------------------------------------------------------------------------------------------------------- the edits
// Point `i` at `local` (2D: z dropped).
Json spline_set_position(const Json& points, std::size_t i, Vec3 local, bool twoD);
// A tangent handle dragged: point `i` becomes a bezier point and the leaving (`out`) or arriving handle is `offset` (local, from the
// point). The other one stays on the same line through the point, opposite, with the length it had (`start` is the handles at the
// press); `breakSymmetry` leaves it exactly where it was. A side the curve does not have (the ends of an open curve) is not written.
Json spline_set_tangent(const Json& points, const SplineHandles& start, std::size_t i, bool out, Vec3 offset,
                        bool breakSymmetry, bool twoD);
// The mode of point `i`. To bezier the handles the curve drew are written (the shape does not change); to smooth or corner the
// handles are removed (a mode that ignores them must not carry them).
Json spline_set_mode(const Json& points, const SplineCurve& curve, std::size_t i, SplineMode mode, bool twoD);
SplineMode spline_next_mode(SplineMode m);  // smooth -> bezier -> corner -> smooth
// A point at `distance` metres along the curve, after the point before it. Between two corners it is a corner, between two smooth
// points a smooth one on the curve (the two spans next to it are refitted by the smooth mode, a few millimetres off), and anywhere
// else the span is split exactly (de Casteljau): the new point and its neighbours become bezier points and the curve does not change.
// `newIndex` gets its index. Roll and width are the curve's there (the width is written only when a neighbour has a width of its own).
Json spline_insert_at(const Json& points, const SplineCurve& curve, double distance, bool twoD, int* newIndex);
// The point `i` removed (the list unchanged when it would leave fewer than kSplineToolMinPoints, or `i` is out of range).
Json spline_remove_point(const Json& points, std::size_t i);
// A new smooth point at `local` after the last one.
Json spline_append_point(const Json& points, Vec3 local, bool twoD);

}  // namespace fa::editor
