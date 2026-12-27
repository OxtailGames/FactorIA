// Road junctions (M110): where 2 to 6 roads (Splines) meet. The pure kernel (no entities, no meshes of a World): it takes the ends of the roads,
// says how far each road must be cut back, and builds the surface that fills the gap with rounded corners. The live system
// (fa/runtime/spline_mesh_system.h, component SplineJunction) and the command spline.connect call it, so a junction in the viewport and one
// that is baked are made by the same code.
//
// The shape. The arms are sorted by the angle they leave the centre. Between two neighbouring arms the edges of the two roads meet in a
// corner; a corner whose arms are less than 180 degrees apart is rounded with an arc of `cornerRadius` that touches both edges, and the roads
// are cut back so that each one ends where the arc starts (a T junction of two 6 m roads and radius 2 cuts the stem 3 + 2 = 5 m back, the
// two straight arms 3 + 2 = 5 m). Arms 180 degrees apart or more are joined by a straight edge. The result is one flat polygon with no
// vertices inside: every mouth (the cut end of a road) is one edge whose two points are exactly the edge points of the road's last ring
// (spline_extrude with the profile "road"), so road and junction share vertices and there is no gap and no overlap.
//
// Space. Everything is in the space of the junction (what the Mat4 of each arm maps the spline's local space to). The roads' own widths are in
// their local units; a uniform scale in the Mat4 is honoured. Deterministic: float and double + - * / sqrt and fa::det trig only.
#pragma once

#include <cstdint>
#include <vector>

#include <string>

#include "fa/core/json.h"
#include "fa/core/math.h"
#include "fa/core/reflect.h"
#include "fa/core/types.h"
#include "fa/scene/components_world.h"  // WorldProblem
#include "fa/scene/mesh_store.h"
#include "fa/scene/spline.h"

namespace fa {

inline constexpr int kSplineJunctionMaxArms = 6;

struct SplineJunctionArm {
    const SplineCurve* curve = nullptr;  // the road's centreline (spline local space)
    bool atEnd = false;                  // the road meets the junction at the END of its curve (false: at its start)
    float halfWidth = 2.0f;  // half the width of the road's surface at that end, in the spline's local units
    Mat4 toJunction;         // the spline's local space -> the junction's space (identity by default)
};

struct SplineJunctionOptions {
    float cornerRadius = 2.0f;  // metres: the radius of the rounded corners (0 = sharp corners)
    int cornerSegments = 6;     // lines per rounded corner, 1..32
    float minTrim =
        0.25f;  // metres: a road is cut back at least this far (so two straight roads still leave a surface)
    float maxGap =
        0.5f;  // metres: the most the road ends may be apart from the centre (spline.connect puts them together)
    float uScale = 1.0f;  // UV in metres: planar, u along the first arm's right, v along its direction, times these
    float vScale = 1.0f;
};

struct SplineJunctionArmResult {
    double trim = 0.0;      // metres along the road's curve to cut away at its junction end (curve units)
    double distance = 0.0;  // the distance along the curve where the road now ends (length - trim, or trim)
    Vec3
        mouthA{};  // the two edge points of the cut end, junction space: A on the counter-clockwise side seen from above
    Vec3 mouthB{};  // and B on the clockwise side. They are vertices of the junction mesh.
};

struct SplineJunctionResult {
    MeshData mesh;  // junction space, one submesh, normals = up
    Vec3 center{};
    Vec3 up{0, 1, 0};
    std::vector<SplineJunctionArmResult> arms;  // in the order of the input
};

// Builds the junction. Errors teach: fewer than 2 or more than 6 arms, a missing curve, a road end farther than maxGap from the others (it
// names the arm and says to run spline.connect), two arms that leave in the same direction, a road shorter than the trim it needs (it says how
// long the trim is and what to lower: cornerRadius, or the width), NaN.
Result<SplineJunctionResult> spline_junction(const std::vector<SplineJunctionArm>& arms,
                                             const SplineJunctionOptions& options);

// ---- the component -------------------------------------------------------------------------------------------------------------------

// SplineJunction: where roads meet. The entity of the component is the junction: its position is where the roads meet (spline.connect puts it
// there) and the surface is a derived child of it, in its local space. `arms` names the Splines and which end of each one meets here. The
// system (fa/runtime/spline_mesh_system.h) builds the surface with spline_junction() and cuts every SplineMesh on those splines back by the
// trim, so the road meshes and the junction meet edge to edge. Why a component of its own and not fields of SplineMesh: a junction belongs
// to several splines at once and to none of their meshes, and a road may meet a junction at each of its two ends.
struct SplineJunction {
    bool enabled = true;
    // [{"spline": "<entity id or name>", "end": "start"|"end", "width": metres}, ...], 2 to 6 entries. `width` (optional, 0 = from the road)
    // is the width of the road's surface where it meets the junction; without it the width of the SplineMesh of that spline (profile and the
    // spline's width), or the spline's own width when it has none.
    Json arms = Json::array();
    float cornerRadius = 2.0f;
    std::int32_t cornerSegments = 6;
    float minTrim = 0.25f;
    float maxGap = 0.5f;
    std::string material;  // "" = the material of the first road's SplineMesh
    std::string texture;   // "" = its texture
    Color color{1, 1, 1, 1};
    float uScale = 1.0f;
    float vScale = 1.0f;
    bool castShadows = true;
    bool collider = false;         // a static mesh collider over the surface
    bool inGroundTexture = false;  // MeshRenderer.inGroundTexture of the generated surface (M128.3)
};

// What is wrong in the data of a SplineJunction (pointers relative to the component, like "/arms/1/end"): not 2 to 6 arms, an arm that is not
// an object with a `spline` string, an unknown `end` ("did you mean"), the same end of the same spline twice, values out of range.
std::vector<WorldProblem> spline_junction_problems(const SplineJunction& junction);

// The kernel options of a component's fields.
SplineJunctionOptions spline_junction_options(const SplineJunction& junction);

void register_spline_junction_components(TypeRegistry& registry);

}  // namespace fa
