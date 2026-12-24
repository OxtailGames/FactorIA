// What the vehicle commands share.
#pragma once

#include "fa/core/json.h"
#include "fa/scene/world.h"

namespace fa {

// The vehicle the argument "entity" names; throws a CommandError that lists the vehicles of the scene.
Entity need_vehicle(World& world, const Json& args);

}  // namespace fa
