// Shells (M111.5): fur, short grass and moss drawn as layers of the surface. The `Shells` component sits next to a MeshRenderer and the
// renderer (engine/render/src/renderer_shells.h) draws the mesh again `layers` times, each copy pushed a little further out along the
// surface normal; a layer keeps only the pixels where a strand passes through it, so the stack of layers reads as thousands of strands
// without one triangle of hair. Everything here is data and pure functions (the number of layers at a distance, the problems of the
// fields); docs/OUTDOORS.md, "Shells".
#pragma once

#include <cstdint>
#include <vector>

#include "fa/core/image.h"
#include "fa/core/math.h"
#include "fa/core/reflect.h"
#include "fa/scene/components_world.h"  // WorldProblem

namespace fa {

inline constexpr int kShellsMinLayers = 2;
inline constexpr int kShellsMaxLayers = 64;

struct Shells {
    std::int32_t layers = 16;          // shell copies of the mesh at the nearest distance (2..64)
    float height = 0.05f;              // metres from the surface to the tips of the longest strands
    float density = 120.0f;            // strands per UV unit along each side (the cells of the strand pattern)
    float thickness = 0.6f;            // 0.05..1: the width of a strand at its root as a share of its cell
    Color rootColor{0.16f, 0.10f, 0.06f, 1.0f};
    Color tipColor{0.58f, 0.45f, 0.30f, 1.0f};
    std::int32_t noise = 1;            // seed of the strand pattern (lengths, positions, colours)
    Vec3 gravity{0.0f, -0.02f, 0.0f};  // metres the tips are pulled by (world space), growing with the square of the height
    float curl = 0.0f;                 // 0..1: how far the strands wave sideways
    float lodDistance = 12.0f;         // metres: up to here every layer is drawn
    float fadeEnd = 30.0f;             // metres: from lodDistance the layers thin out, and from here none is drawn
    bool castShadows = false;          // the layers cast shadows (costs a shadow pass of every layer)
    float windStrength = 0.0f;         // metres the tips sway by in a breeze of their own (0 = none)
    float sceneWind = 1.0f;            // how much the scene's wind (SceneSettings.wind) leans the strands (0 = ignores it)
};

// The number of shell layers drawn for a camera `distance` metres from the entity (0 = none: only the mesh itself): all of `layers`
// up to lodDistance, then fewer (never below 2) until fadeEnd, none from fadeEnd on. `quality` (0..1) scales the count (the graphics
// preset's share of layers; 1 = as authored; the result is still at least 2 while any layer is drawn). A negative `distance` counts as
// the nearest, a NaN one as the farthest (nothing drawn), a NaN `quality` as 1. A pure function: the same inputs give the same count on
// every machine.
int shells_layers_at(const Shells& s, float distance, float quality = 1.0f);

// The problems of the data of one Shells: errors for fields that contradict each other, warnings for settings that do nothing.
std::vector<WorldProblem> shells_problems(const Shells& s);

// Registers the component (components_world.cpp calls it for a Mesh3D player).
void register_shells_components(TypeRegistry& registry);

}  // namespace fa
