// The headset's pointers for the UI in the world (docs/UI_WORLD.md): each hand's ray and finger tip, and the eyes with a
// pinch.
#pragma once

#include <vector>

#include "fa/ui/ui.h"

namespace fa {

class Input;
class Physics;

// This frame's pointers, for UiSystem::set_canvas_pointers. Empty without a headset.
std::vector<UiCanvasPointer> xr_canvas_pointers(World& world, const Input& input, Physics& physics, const UiSystem& ui,
                                                float dt);

}  // namespace fa
