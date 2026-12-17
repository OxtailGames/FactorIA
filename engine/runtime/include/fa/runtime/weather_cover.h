// The cover map of the precipitation (fa/scene/precipitation.h, docs/outdoors/OUTDOORS_WEATHER.md, "Precipitation"): the rays. The scene
// module cannot ask the physics world, so the engine calls this right after update_precipitation(): while the map is
// active it casts kPrecipRaysPerStep cells: from each one a ray straight up (the roof, kPrecipHeight metres long) and a
// ray straight down (the ground, kPrecipGroundDepth metres long), both from the camera's height, so at least 2 *
// kPrecipRaysPerStep raycasts a step (a ray whose first hit is a body that moves casts a second one that lists up to 32
// hits to look through it: up to twice that); a Terrain is sampled for its height too, whatever its collider. Only
// static colliders make a roof or a ground: a body that is not Static (a crate), a CharacterController3D (the player)
// and a collider that is the child of one of them are looked through, so the map does not flicker with what moves.
// Nothing happens while the map is not active.
#pragma once

#include "fa/physics/physics.h"
#include "fa/scene/precipitation.h"
#include "fa/scene/world.h"

namespace fa {

void update_weather_cover(World& world, Physics& physics);

}  // namespace fa
