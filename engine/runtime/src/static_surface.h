// Is a collider part of the static world (private to the runtime)? The weather cover map and the footprints look through whatever
// moves, so that a roof or a ground does not flicker with a crate, a vehicle or the player.
#pragma once

#include "fa/scene/components.h"
#include "fa/scene/world.h"

namespace fa {

// True when `e` cannot move: neither it nor an ancestor has a RigidBody3D that is not Static or a CharacterController3D
// (the player's capsule has no body), so a Collider3D child of a dynamic body moves with it. A collider with no body at
// all is static.
inline bool is_static_surface(const World& world, Entity e) {
    for (int depth = 0; !e.is_null() && depth < 256; e = world.parent(e), ++depth) {
        if (const RigidBody3D* rb = world.get<RigidBody3D>(e); rb && rb->type != BodyType::Static) return false;
        if (world.get<CharacterController3D>(e)) return false;
    }
    return true;
}

}  // namespace fa
