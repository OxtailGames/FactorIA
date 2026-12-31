#pragma once
// The viewport's preview of the interaction kit for a selected entity: where the hands go on an XRGrabbable with attach
// points, and how far an XRSocket takes from.

#include <functional>

#include "fa/core/math.h"
#include "fa/scene/world.h"
#include "scene_overlay.h"

namespace fa::editor {

// `eye` and `forward` are the camera's (a point behind it is not drawn); `project` maps a world point to the screen.
void draw_xr_gizmo(SceneOverlay& dl, const World& world, Entity entity, Vec3 eye, Vec3 forward,
                   const std::function<Vec2(Vec3)>& project);

}  // namespace fa::editor
