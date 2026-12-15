// Meshes along a spline (M110): the pure kernels that turn a SplineCurve (spline.h) into geometry. They know nothing of entities, meshes
// in a World or model documents; the live mesh, the bake command and the model-document op of a later package call them, so a road in the
// viewport and a baked road are made by the same code.
//
// Everything is deterministic: the same curve and options give the same bytes on every machine (float maths with + - * / sqrt and fa::det
// for trig and cosh; the jitter is an integer hash of `seed`, never a random generator). A degenerate input (no points, one point, a
// zero-length curve, an all-zero profile) never gives NaN: it is either a teaching error or a mesh without triangles where that is
// harmless. Results are checked against kMaxProceduralVertices / kMaxProceduralIndices before anything is allocated.
//
// The frame of the curve at a distance is (right, up, tangent) with right = cross(tangent, up) (spline.h). Spline meshes are made in
// the SPLINE's local space; the caller applies the entity's transform.
#pragma once

#include <cstdint>
#include <vector>

#include "fa/core/math.h"
#include "fa/core/types.h"
#include "fa/scene/mesh_store.h"
#include "fa/scene/model_game_ready.h"  // ModelHull
#include "fa/scene/spline.h"

namespace fa {

// ---- spline_extrude: a profile swept along the curve -----------------------------------------------------------------------------------

enum class SplineSampling : std::int32_t {
    Adaptive,  // finer where the curve bends: a ring at least every `maxStep` metres, and another whenever the tangent would turn by more
               // than `maxAngleDeg` between two rings
    Fixed,     // rings evenly spaced, the fewest that keep every gap at most `step` metres
};

struct SplineExtrudeOptions {
    // The cross-section in the plane of the curve's frame, in metres: x = towards `right`, y = towards `up`. At least 2 points (consecutive
    // duplicates are dropped), at most kSplineExtrudeMaxProfile. An OPEN profile is a ribbon whose visible face is on the LEFT of the
    // direction the points are listed (a road listed left to right faces up). A CLOSED profile is a solid: it is reversed when it is
    // clockwise, and its faces look outwards.
    std::vector<Vec2> profile;
    bool closedProfile = false;
    // Profile points (indices into `profile`) whose corner is hard (two normals); every other corner is hard when the edges turn by more
    // than `creaseDeg`. Ends of an open profile need no entry.
    std::vector<int> hardPoints;
    float creaseDeg = 50.0f;

    SplineSampling sampling = SplineSampling::Adaptive;
    float maxStep = 2.0f;       // Adaptive: the longest gap between rings, metres (> 0)
    float maxAngleDeg = 10.0f;  // Adaptive: the most the tangent may turn between two rings, degrees (> 0)
    float step = 1.0f;          // Fixed: the gap between rings, metres (> 0)

    // Profile x is multiplied by (the spline's width at the ring) / referenceWidth when `useWidth` (the spline component's `width` is the
    // usual reference). A width of 0 collapses the profile to x = 0 there. The y of the profile is never scaled.
    bool useWidth = false;
    float referenceWidth = 4.0f;

    // Only the stretch [rangeStart, rangeEnd] of the curve (metres along it, clamped to [0, length]; rangeEnd < 0 = the length). A road
    // between two junctions is one range.
    double rangeStart = 0.0;
    double rangeEnd = -1.0;

    // UVs in metres: v = (distance along the curve) * vScale, continuous (also at the seam of a closed curve, where the last ring has the
    // position of the first one and v = length * vScale: the texture repeats there, not jumps); u = (length of the profile up to the point)
    // * uScale, from 0 at the first profile point to the perimeter at its last (a closed profile repeats its first point at the end).
    float uScale = 1.0f;
    float vScale = 1.0f;

    // Closes the two ends of an OPEN curve with a polygon (the profile is triangulated). Needs a closedProfile; asking for caps with an open
    // profile is an error. A curve that loops back to its start (closed, whole range) has no ends: caps are ignored.
    bool caps = false;
    bool flipFaces = false;  // reverses every triangle and normal (a ribbon seen from below)
};
inline constexpr std::size_t kSplineExtrudeMaxProfile = 256;

// The mesh, in the spline's local space, one submesh. Errors teach: a curve with no length, a profile that is too short, NaN, caps with an
// open profile, a mesh over the vertex limit (it says how many rings and what to raise or lower).
// `vertexDistance` (optional) gets, for every vertex of the mesh, the distance along the curve of the ring it is on (a cap vertex has the one
// of its end ring): what spline_collision_pieces needs to cut the mesh without searching the curve.
Result<MeshData> spline_extrude(const SplineCurve& curve, const SplineExtrudeOptions& options,
                                std::vector<double>* vertexDistance = nullptr);

// The distances at which spline_extrude puts its rings (first = range start, last = range end), exposed so tests and callers (for example a
// road that must place its markings on a ring) see the same sampling. Empty when the curve or range has no length.
// The rings depend ONLY on the curve and the sampling options (sampling, maxStep, maxAngleDeg, step, range), never on the profile: a road, its
// kerbs and its sidewalks extruded with the same sampling options have their rings at the same distances, so their edges meet without gaps.
std::vector<double> spline_extrude_distances(const SplineCurve& curve, const SplineExtrudeOptions& options);

// ---- spline_repeat: a model piece tiled along the curve --------------------------------------------------------------------------------

enum class SplineRepeatMode : std::int32_t {
    Bend,  // every vertex is moved by the frame of the curve at its own distance: rails and walls that follow the bends. A piece needs
           // vertices along its length to bend (a 2-vertex-long box stays straight between its ends).
    Place,  // rigid copies, each one placed at one spot (its centre along the axis) with the frame there: posts, lamps
};
enum class SplineRepeatFit : std::int32_t {
    Stretch,  // whole pieces fill the range exactly: Bend scales each piece along the axis, Place spreads the spots evenly
    KeepSize,  // pieces keep their size: Bend puts them end to end from the start of the range (the rest is a gap at the end, or at both
               // ends with `centered`); Place uses the pitch pieceLength + spacing
};
enum class SplineAxis : std::int32_t { X, Y, Z };

struct SplineRepeatOptions {
    // The piece's direction of travel; its length is its bounds along it. The "up" of the piece is the next axis after `axis` and its
    // side the one after that (Z: up = Y, side = X; X: up = Z, side = Y; Y: up = X, side = Z), so the piece is only rotated, never
    // mirrored: its +side points to the LEFT of the direction of travel.
    SplineAxis axis = SplineAxis::Z;
    SplineRepeatMode mode = SplineRepeatMode::Bend;
    SplineRepeatFit fit = SplineRepeatFit::Stretch;
    float spacing = 0.0f;     // metres between pieces (>= 0)
    bool centered = false;    // KeepSize: split the leftover length between the two ends
    double rangeStart = 0.0;  // metres along the curve; rangeEnd < 0 = the length
    double rangeEnd = -1.0;
    // Per-instance variation from `seed` (an integer hash of seed and instance index; the same seed gives the same bytes). Offsets are in
    // metres along (side, up) of the curve's frame, both modes. Yaw (degrees about the curve's up) and scale are Place only: with Bend they
    // are an error (a bent piece has no spot to turn about).
    std::uint32_t seed = 0;
    float jitterSide = 0.0f;
    float jitterUp = 0.0f;
    float jitterYawDeg = 0.0f;
    float jitterScale = 0.0f;  // each instance is scaled by 1 + (-j..j), uniformly
};
inline constexpr std::size_t kSplineRepeatMaxInstances = 100000;

// The tiled mesh: the piece's positions, normals, tangents (w kept), uvs, colors and submeshes (same order and materials, one run per piece
// submesh over all instances) for each instance. Errors: an empty or zero-length piece, a range with no length, too many instances or
// vertices, jitter that does not fit the mode. A range shorter than one piece gives a mesh with no instances, which is an error with a hint.
// `vertexDistance` (optional) gets the distance along the curve of every vertex: Bend, the distance the vertex was put at; Place, the one of
// its instance's spot.
Result<MeshData> spline_repeat(const SplineCurve& curve, const MeshData& piece, const SplineRepeatOptions& options,
                               std::vector<double>* vertexDistance = nullptr);

// ---- spline_cable: cables hanging between points ---------------------------------------------------------------------------------------

enum class SplineCableShape : std::int32_t {
    Catenary,  // the hanging-chain curve (cosh): the shape of a cable under its own weight
    Parabola,  // the cheaper approximation 4 s (1 - s), the shape of a loaded suspension cable
};

struct SplineCableOptions {
    // Where a cable starts and ends: at every control point of the curve (everyMetres <= 0), or at every `everyMetres` along it (a pole
    // every 30 m). The anchors are on the curve; the cable between two of them hangs below the straight line joining them.
    float everyMetres = 0.0f;
    SplineCableShape shape = SplineCableShape::Catenary;
    // The drop of the lowest point below the middle of the chord, along `gravity`. `sag` is metres, or a fraction of the chord length when
    // `sagIsRatio`. The catenary is exact for a level cable; on a sloped chord the same curve is hung from the chord and dropped by gravity.
    float sag = 0.5f;
    bool sagIsRatio = false;
    Vec3 gravity{0.0f, -1.0f, 0.0f};  // direction of the drop in the spline's local space (normalised; zero = -Y)
    float radius = 0.02f;             // tube radius, metres (> 0)
    int sides = 6;                    // 3..64
    int segments = 12;                // pieces per cable, 1..256
    bool endCaps = false;
    float uScale = 1.0f;  // u around the tube = (angle fraction) * (circumference in metres) * uScale
    float vScale = 1.0f;  // v = length along the cable * vScale
};
inline constexpr int kSplineCableMaxCables = 4096;

// All the cables in one mesh (a tube each). Errors: no length, a non-positive radius or too many sides/segments/cables/vertices.
Result<MeshData> spline_cable(const SplineCurve& curve, const SplineCableOptions& options);
// The point of a cable at fraction s in [0, 1] between anchors a and b (what spline_cable draws, at the centre of the tube): for tests and
// for callers that hang something on the cable.
Vec3 spline_cable_point(Vec3 a, Vec3 b, float sag, SplineCableShape shape, Vec3 gravity, float s);

// ---- collision pieces ------------------------------------------------------------------------------------------------------------------

enum class SplineCollisionShape : std::int32_t {
    Hull,  // the convex hull of the piece's vertices (a flat piece falls back to its box)
    Box,   // the box of the piece in the curve's frame at its middle (8 points)
};
struct SplineCollisionOptions {
    double maxLength = 4.0;  // metres of curve one piece covers (> 0)
    SplineCollisionShape shape = SplineCollisionShape::Hull;
    int maxHullVertices = 64;  // 4..kGameReadyMaxHullVertices
    double startDistance =
        0.0;  // the distance of the mesh's first ring along the curve: pieces are cut at startDistance + k * maxLength
};
struct SplineCollisionPiece {
    ModelHull hull;
    double start = 0.0, end = 0.0;  // metres along the curve this piece was cut from
};
inline constexpr std::size_t kSplineCollisionMaxPieces = 4096;

// Splits a mesh made along `curve` (spline_extrude, spline_repeat) into convex pieces: each triangle goes to the piece of the distance of the
// curve nearest to its centroid. Long thin meshes then need no concave mesh collider: one convex shape per stretch (every vertex of the mesh is
// inside, or on, the hull of its piece, up to the hull vertex limit). Pieces with no triangles are skipped; order = along the curve.
// This form searches the curve once per triangle (slow on a long curve) and picks the WRONG branch where the curve doubles back close to
// itself (a hairpin); for a mesh the kernels made, use the overload below.
Result<std::vector<SplineCollisionPiece>> spline_collision_pieces(const SplineCurve& curve, const MeshData& mesh,
                                                                  const SplineCollisionOptions& options);
// The same, but each triangle goes to the piece of the mean of the distances of its three vertices (`vertexDistance`, one per vertex of
// `mesh`, as spline_extrude and spline_repeat give them): no search, and a hairpin is cut by the curve's own distance, not by what is
// nearby. An error when its size is not the mesh's vertex count.
Result<std::vector<SplineCollisionPiece>> spline_collision_pieces(const SplineCurve& curve, const MeshData& mesh,
                                                                  const SplineCollisionOptions& options,
                                                                  const std::vector<double>& vertexDistance);

}  // namespace fa
