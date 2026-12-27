#pragma once
// The comfort vignette of a player that moves (XRLocomotion.vignetteNow): the camera that looks from a player with one
// darkens the edges of its picture, through the vignette of its post stack.

#include <memory>

#include "fa/scene/world.h"
#include "postprocess_resolve.h"

namespace fa {

// Adds the vignette to `camera`'s post stack (a copy: the stack of the frame may be shared) with its middle at `center`
// (0..1, top left). Nothing for a camera that does not hang from an XRLocomotion, or while it is 0.
void apply_comfort_vignette(World& world, Entity camera, std::shared_ptr<const render::PostStack>& stack, Vec2 center);

}  // namespace fa
