// Splines (M110): the `Spline` component (a curve through points, in the entity's local space), the `SplineFollower` component (moves an
// entity along one), and the maths every later feature of the milestone (roads, rivers, fences, followers, the editor's gizmos) builds on.
//
// The maths is local space and deterministic: positions, lengths and frames are computed in double precision with + - * / and sqrt
// only (and fa::det for the few angles), so the same points give the same bits on every machine. Nothing here reads a clock or a
// random number. A caller that caches a SplineCurve rebuilds it when World::entity_revision(entity) changes.
//
// The curve. Each span between two neighbouring points is one cubic Bezier segment (P0, C1, C2, P3):
//   smooth: the handle is the one of the CENTRIPETAL Catmull-Rom curve (alpha 0.5) through the neighbouring points. It does not loop or
//           overshoot where the points are unevenly spaced, and it has a continuous tangent through the point. The ends of an open
//           curve use a mirrored phantom point, so the first and the last span bend gently instead of straightening.
//   bezier: the handle is `position + tangentOut` (leaving) or `position + tangentIn` (arriving): offsets from the point.
//   corner: the handle lies a third of the way along the chord, so a span between two corners is an exactly straight segment, and the
//           curve has a sharp corner at the point.
// A span whose two ends use different modes takes each end's handle from its own mode.
//
// The table. Every span is cut into a fixed number of pieces (about one per 0.25 m of its control polygon, 8..256), and the table
// keeps the arc length, the position, the tangent and the frame at each cut. Lengths are sums of chords in double precision: for a
// 100 m span of curvature radius 50 m the length is within 0.3 mm. A curve has at most kSplineMaxPoints points, so at most
// 1024 * 256 table entries (about 19 MB).
//
// The frame (SplineSample::up and ::right). Rotation-minimising: the frame at the start is the reference `up` made perpendicular to
// the tangent, and it is carried along the curve by the double reflection method (the one model_sweep uses), so it never flips on a
// helix or a loop. The per-point `roll` (degrees, interpolated linearly in arc length between the points) turns it about the tangent
// on top: positive roll turns `up` towards `right`. On a closed curve the carried frame comes back to the seam turned by some angle
// (the twist of the curve); that residual is spread evenly over the arc length so the frame at the end equals the one at the start.
// A curve that is not planar-symmetric therefore has a slow twist of the frame, never a jump. Where the tangent is parallel to the
// reference `up` (a vertical start) the start frame uses (0,0,-1) instead, or (1,0,0).
// 2D curves (SplineSpace::Space2D) drop z: the curve stays in the XY plane, `right` is the in-plane normal on the right of the travel
// direction (tangent turned 90 degrees clockwise) and `up` is +Z (towards the viewer); roll does not apply.
//
// Distances. Beyond the ends of an open curve a distance clamps to 0 or to the length; on a closed curve it wraps.
// Degenerate input never gives NaN: no points = a curve of length 0 at the origin, one point = a curve of length 0 at that point,
// coincident points = spans of length 0 (the curve is as long as the other spans), tangent (1,0,0) where none is defined.
#pragma once

#include <cstdint>
#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/math.h"
#include "fa/core/reflect.h"
#include "fa/core/types.h"
#include "fa/scene/components_world.h"  // WorldProblem

namespace fa {

// How a Spline's points are connected (Spline.space).
enum class SplineSpace : std::int32_t { Space3D, Space2D };

// What a SplineFollower does at the end of the spline (SplineFollower.mode).
enum class SplineFollowMode : std::int32_t { Once, Loop, PingPong };

// How a SplineFollower turns its entity (SplineFollower.orient).
enum class SplineOrient : std::int32_t { None, Tangent, TangentAndRoll };

// One point's way of leaving and arriving (Spline.points[i].mode).
enum class SplineMode : std::int32_t { Smooth, Bezier, Corner };

inline constexpr int kSplineMaxPoints = 1024;  // Spline.points: at most this many (the rest is ignored and reported)
inline constexpr int kSplineMaxSamples = 100000;  // spline_samples_uniform returns at most this many samples
inline constexpr float kSplineMaxCoordinate = 1.0e7f;  // metres: the most a point or a handle may be away from the origin
inline constexpr float kSplineMaxRoll = 3600.0f;       // degrees (ten turns)
inline constexpr float kSplineMaxWidth = 10000.0f;     // metres

// The component: a curve through `points`, in the entity's local space. Points are Json (the list of objects below), changed through
// scene.set_component / entity.set or the editor; a caller that caches the curve compares World::entity_revision.
struct Spline {
    // [{"position":[x,y,z], "tangentIn":[x,y,z], "tangentOut":[x,y,z], "roll":deg, "width":m, "mode":"smooth"|"bezier"|"corner"}, ...];
    // only `position` is required. At most kSplineMaxPoints. Default: two points, 10 m apart along +X.
    Json points = Json::parse(R"([{"position":[0,0,0]},{"position":[10,0,0]}])");
    bool closed = false;                    // the last point joins the first
    SplineSpace space = SplineSpace::Space3D;
    float width = 4.0f;                     // metres: the width of a point that has no "width" of its own
    Vec3 up{0.0f, 1.0f, 0.0f};              // the reference up of the frames (3D only)
};

// The follower: moves its own entity along the Spline of the entity `spline` (the data only: the system that moves entities comes with
// the follower package of M110).
struct SplineFollower {
    Entity spline = kNullEntity;
    float speed = 5.0f;  // metres per second along the curve (negative = backwards)
    SplineFollowMode mode = SplineFollowMode::Once;
    SplineOrient orient = SplineOrient::None;
    Vec3 offset{0.0f, 0.0f, 0.0f};  // metres, in the frame of the curve: x = right, y = up, z = along the tangent
    float startDistance = 0.0f;     // metres from the start of the curve where the follower starts
    bool playing = true;
    float distance = 0.0f;          // runtime: metres travelled along the curve now (not saved, hashed with the world)
    std::int32_t direction = 1;     // runtime: +1 forwards, -1 backwards (ping-pong, or a negative speed) (not saved, hashed)
};

// One point of a Spline, parsed from `Spline.points[i]` (defaults filled in).
struct SplinePoint {
    Vec3 position{};
    Vec3 tangentIn{};   // handle offset from `position` for the span that arrives here (mode bezier)
    Vec3 tangentOut{};  // handle offset from `position` for the span that leaves here (mode bezier)
    float roll = 0.0f;  // degrees
    float width = 4.0f;  // metres
    SplineMode mode = SplineMode::Smooth;
};

// The points of a `Spline.points` Json. Lenient: a missing or wrong value takes its default, an entry with no usable `position` is
// skipped, entries after kSplineMaxPoints are ignored (spline_problems reports each of these). A position or handle given as [x, y]
// has z = 0. `defaultWidth` is the width of an entry with none.
std::vector<SplinePoint> spline_points_from_json(const Json& points, float defaultWidth);

// What is wrong in `Spline.points` (pointers like "/points/3/mode" relative to the component): wrong types, a missing position, values out
// of range, unknown keys and modes with "did you mean", handles on a point whose mode ignores them, too many points.
std::vector<WorldProblem> spline_problems(const Json& points);
// The same, plus what depends on the other fields (a closed spline with fewer than 3 points, a zero `up`).
std::vector<WorldProblem> spline_problems(const Spline& spline);

// Where on the curve, with its frame (see the notes at the top of this file).
struct SplineSample {
    Vec3 position{};
    Vec3 tangent{1.0f, 0.0f, 0.0f};  // unit, the direction of increasing distance
    Vec3 up{0.0f, 1.0f, 0.0f};       // unit, perpendicular to the tangent, roll applied
    Vec3 right{0.0f, 0.0f, 1.0f};    // unit, cross(tangent, up) (3D) or the clockwise in-plane normal (2D)
    float roll = 0.0f;               // degrees applied to the frame, interpolated between the points
    float width = 0.0f;              // metres, interpolated linearly in distance between the points
    double distance = 0.0;           // metres along the curve, after clamping or wrapping
};

struct SplineNearest {
    double distance = 0.0;         // along the curve (0 when there are no points)
    Vec3 position{};               // the nearest point of the curve
    double squaredDistance = 0.0;  // squared metres from the query to `position`
};

struct SplineBounds {
    Vec3 min{};
    Vec3 max{};
};

// Internal tables of SplineCurve (read-only for callers).
struct SplineSpan {
    double p0[3], c1[3], c2[3], p3[3];  // the cubic Bezier
    double dist0 = 0.0;                 // arc length at the start of the span
    double length = 0.0;
    float roll0 = 0.0f, roll1 = 0.0f, width0 = 0.0f, width1 = 0.0f;
};
struct SplineTableEntry {
    double dist = 0.0;
    double t = 0.0;     // parameter in the span
    double pos[3] = {0, 0, 0};
    Vec3 tangent{1.0f, 0.0f, 0.0f};
    Vec3 up{0.0f, 1.0f, 0.0f};  // the carried frame, before roll
    std::uint32_t span = 0;
};

// A spline ready to be queried: the spans and the arc-length table. Built by build_spline_curve; cheap to copy-move, not cheap to build
// (a table entry per ~0.25 m), so cache it and rebuild when the entity's revision changes.
struct SplineCurve {
    std::size_t pointCount = 0;  // points used (at most kSplineMaxPoints)
    bool closed = false;         // closed and at least 2 points
    bool twoD = false;
    double length = 0.0;         // metres
    std::vector<SplinePoint> points;
    std::vector<SplineSpan> spans;
    std::vector<SplineTableEntry> table;  // empty when there are fewer than 2 points
};

// Builds the curve of a component, or of a list of points. `up` is the reference up of the frames (a zero vector means +Y).
SplineCurve build_spline_curve(const Spline& spline);
SplineCurve build_spline_curve(const std::vector<SplinePoint>& points, bool closed, SplineSpace space, Vec3 up);

// Length in metres.
double spline_length(const SplineCurve& curve);
// The position and frame at `distance` metres (clamped or wrapped, NaN = 0).
SplineSample spline_sample(const SplineCurve& curve, double distance);
// Samples every `step` metres from 0, and an open curve also at its very end (so the last gap can be shorter). A closed curve does not
// repeat the start at the end. step <= 0 or not finite: no samples. At most kSplineMaxSamples (the step is raised to fit).
std::vector<SplineSample> spline_samples_uniform(const SplineCurve& curve, double step);
// The point of the curve nearest to `point` (the global minimum: a scan of the table, then a refinement inside the best piece; the
// first of equal candidates wins). In a 2D curve the z of `point` is ignored.
SplineNearest spline_nearest(const SplineCurve& curve, Vec3 point);
// The box around the centreline (exact: the extremes of every Bezier span).
SplineBounds spline_bounds(const SplineCurve& curve);

void register_spline_components(TypeRegistry& registry);

}  // namespace fa
