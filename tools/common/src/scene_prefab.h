// The prefab that goes next to an imported .glb when the scene has cameras or lights (no loader of the engine reads them
// from a model file). Shared by the importers that write a GltfScene.
#pragma once

#include <string>

#include "fa/core/json.h"
#include "fa/tooling/gltf_scene.h"

namespace fa::assets_detail {

// A factoria.prefab/1 document: the model at `modelPath` (project-relative) on the root entity, playing its first clip,
// and one child per camera and light, placed where its node is at rest. Cameras are not `primary`: adding the prefab to
// a scene does not take over the view.
Json scene_prefab(const GltfScene& scene, const std::string& name, const std::string& modelPath);

}  // namespace fa::assets_detail
