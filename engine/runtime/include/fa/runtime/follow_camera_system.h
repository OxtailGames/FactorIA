// Moves the entities with a FollowCamera (fa/scene/follow_camera.h) in the fixed step, after everything that moves their
// targets. All it remembers is in the component. docs/VEHICLES_CAMERA.md.
#pragma once

#include "fa/runtime/entity_input.h"
#include "fa/scene/world.h"

namespace fa {

class Input;
class Physics;

void update_follow_cameras(World& world, Physics& physics, const EntityInputs& inputs, float dt);

}  // namespace fa
