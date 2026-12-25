// The entities of the player's room (RealRoom on the XROrigin; docs/XR_MIXED_REALITY.md, "The room").
#pragma once

#include <map>
#include <string_view>

#include "fa/platform/room.h"
#include "fa/platform/xr_types.h"
#include "fa/scene/world.h"

namespace fa {

// What is not in a World snapshot: which piece each entity's hidden mesh was made from, by entity index. It is only
// ever compared with the room of the step, so a stale or empty one costs a mesh made again and nothing else.
using XrRoomMeshes = std::map<std::uint32_t, real_room::PiecePtr>;

// Once per step, before the physics sync: makes, moves and destroys the entities so that they are `room`, as the
// active origin's RealRoom asks. Everything it needs is in the world and its arguments, so a rewound or replayed step
// does the same.
void update_room_entities(World& world, const real_room::RoomPtr& room, const xr::Tracking& tracking,
                          XrRoomMeshes& meshes);

// The entity of a piece of the room, or kNullEntity.
Entity room_piece_entity(const World& world, std::string_view piece);

}  // namespace fa
