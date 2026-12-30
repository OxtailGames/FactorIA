// SplineMesh (M110): a live mesh along a Spline (a road, a rail, a fence, a wall, a pipe, a cable), with colliders, rebuilt when the spline is
// edited. This file holds the component and the parsing of its fields into the options of the kernels of model_spline.h; the system that
// keeps the mesh and its colliders is in fa/runtime/spline_mesh_system.h. The parsing is a plain function so that the command that bakes
// the same mesh into a model document (a later package) reads the fields the same way and a road in the viewport and a baked road are made
// by the same code.
#pragma once

#include <cstdint>
#include <string>
#include <vector>

#include "fa/core/json.h"
#include "fa/core/math.h"
#include "fa/core/reflect.h"
#include "fa/core/types.h"
#include "fa/scene/components_world.h"  // WorldProblem
#include "fa/scene/model_spline.h"

namespace fa {

enum class SplineMeshKind : std::int32_t { Extrude, Repeat, Cable };
enum class SplineMeshRepeatMode : std::int32_t { Bend, Place };
enum class SplineMeshCollider : std::int32_t { None, Mesh, Pieces, Segments };
enum class SplineMeshWidth : std::int32_t { Auto, On, Off };

inline constexpr int kSplineMeshMaxPieces =
    64;  // SplineMesh collider "pieces": at most this many convex pieces per component
inline constexpr int kSplineMeshMaxSegments =
    128;  // collider "segments": at most this many mesh colliders per component

struct SplineMesh {
    bool enabled = true;
    Entity spline = kNullEntity;  // the entity with the Spline; empty = this entity
    SplineMeshKind kind = SplineMeshKind::Extrude;

    // ---- extrude
    std::string profile = "road";        // a preset of spline_mesh_profile_names()
    Json profilePoints = Json::array();  // [[x, y], ...] in metres; not empty = replaces the preset
    bool closedProfile = false;          // custom profile only: the outline is a solid
    SplineMeshWidth useWidth =
        SplineMeshWidth::Auto;  // scale the profile by the spline's width: auto = presets road and path
    float referenceWidth = 4.0f;
    bool caps = true;
    bool flipFaces = false;

    // ---- repeat
    std::string piece;  // a model: .glb/.gltf, a *.model.json or a "mesh:N" of a script
    SplineAxis axis = SplineAxis::Z;
    SplineMeshRepeatMode repeatMode = SplineMeshRepeatMode::Bend;
    SplineRepeatFit fit = SplineRepeatFit::Stretch;
    float spacing = 0.0f;
    bool centered = false;
    std::int32_t seed = 0;
    float jitterSide = 0.0f;
    float jitterUp = 0.0f;
    float jitterYaw = 0.0f;
    float jitterScale = 0.0f;

    // ---- cable
    float sag = 0.5f;
    bool sagIsRatio = false;
    float radius = 0.02f;
    std::int32_t sides = 6;
    std::int32_t segments = 12;
    float everyMetres = 0.0f;
    SplineCableShape cableShape = SplineCableShape::Catenary;

    // ---- common
    std::string material;  // a *.material.json
    std::string texture;   // base colour texture
    Color color{1, 1, 1, 1};
    float uScale = 1.0f;
    float vScale = 1.0f;
    SplineSampling sampling = SplineSampling::Adaptive;
    float maxStep = 2.0f;
    float maxAngleDeg = 10.0f;
    float step = 1.0f;
    float rangeStart = 0.0f;
    float rangeEnd = -1.0f;
    SplineMeshCollider collider = SplineMeshCollider::None;
    float pieceLength = 4.0f;
    bool castShadows = true;
    bool inGroundTexture = false;  // MeshRenderer.inGroundTexture of the generated mesh (M128.3)
};

// A named cross-section: points in metres, x towards the curve's right, y up, listed left to right.
struct SplineMeshProfile {
    std::string name;
    std::vector<Vec2> points;
    bool closed = false;
    std::string what;           // one line for the doc string
    bool followsWidth = false;  // useWidth "auto" turns the width on for it (the ribbons)
};
const std::vector<SplineMeshProfile>& spline_mesh_profiles();
std::vector<std::string> spline_mesh_profile_names();

// Everything the kernels need, from the fields of a SplineMesh. `extrude` is filled for kind extrude (its profile from `profile` or
// `profilePoints`), `repeat` for kind repeat, `cable` for kind cable; `collision` always (maxLength = pieceLength). The errors teach (the
// field, the value, the fix, "did you mean" for a preset). It does not read files: `piece` is loaded by the caller.
struct SplineMeshOptions {
    SplineMeshKind kind = SplineMeshKind::Extrude;
    SplineExtrudeOptions extrude;
    SplineRepeatOptions repeat;
    SplineCableOptions cable;
    SplineCollisionOptions collision;
    std::string piece;
};
Result<SplineMeshOptions> spline_mesh_options(const SplineMesh& mesh);

// What is wrong in the data of a SplineMesh (pointers relative to the component, like "/profilePoints/2"): a custom profile that is not a
// list of [x, y], an unknown preset, a repeat with no piece, values out of range, options of another kind that do nothing. The scene loader
// reports them; the system reports what only the build can know (a piece that cannot be read, too many vertices).
std::vector<WorldProblem> spline_mesh_problems(const SplineMesh& mesh);

void register_spline_mesh_components(TypeRegistry& registry);

}  // namespace fa
