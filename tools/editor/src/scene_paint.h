// Painting on a model in the scene viewport (View > Model paint; docs/editor/EDITOR_MODELING.md, "Painting in the scene").
// The brush, the stroke, the command and the undo steps are the Model panel's (model_paint_tool.h); what is here is the
// entity: its transform against the model's space, and what is in front of it. scene_paint_tool.cpp.
#pragma once

#include <cstdint>
#include <optional>
#include <set>
#include <string>

#include "fa/core/math.h"
#include "fa/scene/mesh_store.h"
#include "fa/tooling/model_paint.h"
#include "surface_pick.h"

namespace fa::editor {

// Where an entity draws a model. A MeshRenderer draws the baked .glb, which is the model document's mesh moved by `offset`
// (gameReady.origin), through the entity's world matrix; paint points are in the document's space.
struct PaintPlacement {
    Mat4 world, inverse;
    Vec3 offset{};
    // The world matrix mirrors (an odd number of negative scales): the renderer culls by winding, so a one-sided surface
    // shows where it faces AWAY from the camera (the model is seen inside out).
    bool mirrored = false;
    bool flat = false;  // a scale of zero: nothing to hit

    static PaintPlacement of(const Mat4& world, Vec3 offset);
    Vec3 to_world(Vec3 model) const { return world.transform_point(model + offset); }
};

struct ScenePaintHit {
    PaintHit hit;  // in the model's space
    float t = 0;   // along the world ray, in the units of its direction
};

// The surface of `mesh` (the canvas's) that the viewport shows along the world ray: the nearest one, and for a mirrored
// entity the nearest that is drawn.
std::optional<ScenePaintHit> raycast_painted(const PaintCanvas& canvas, const MeshData& mesh,
                                             const PaintPlacement& placement, Vec3 origin, Vec3 direction);

// What the window says about the radius (metres of the model) on an entity with this world matrix; "" when the entity is
// not scaled.
std::string paint_radius_note(const Mat4& world, float radius);

struct ScenePaintUi {
    bool wasOpen = false, modelerWasPainting = false;
    bool tabShown = false;  // the window is in front of the tabs it shares a place with: behind them the brush is off
    // the target: the selected entity when it has a MeshRenderer ("" = none)
    std::string target, mesh, scene;
    std::string doc;  // the model document `mesh` was baked from ("" = `why` says why the brush is off)
    std::string why;
    std::int64_t manifestTime = -1;  // of assets.json when `doc` was read
    // what is in front of the model
    std::set<std::string> warmed;  // meshes whose triangles are read already
    bool ready = false;            // every mesh of the scene is
    SurfaceScene occluders;
    std::uint64_t collectedFrame = 0;
    std::uint64_t frameSeen = 0;  // the last frame the viewport gave the brush the mouse
    std::string behind;           // the name of the entity in front of the model under the mouse
    std::optional<PaintPlacement> place;
};

}  // namespace fa::editor
