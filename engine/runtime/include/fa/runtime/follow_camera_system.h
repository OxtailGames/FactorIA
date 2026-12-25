// Moves the entities with a FollowCamera (fa/scene/follow_camera.h) in the fixed step, after everything that moves their
// targets. All it remembers is in the component. docs/VEHICLES_CAMERA.md.
#pragma once

#include "fa/scene/world.h"

namespace fa {

class Input;
class Physics;

void update_follow_cameras(World& world, Physics& physics, const Input& input, float dt);

}  // namespace fa
