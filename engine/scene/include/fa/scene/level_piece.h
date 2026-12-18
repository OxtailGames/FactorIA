// Measuring a level piece (a room, corridor or junction prefab instance) for level.assemble: the world-space box that overlaps are
// rejected with, and the world position and facing of every Connector on it.
#pragma once

#include <optional>
#include <string>
#include <vector>

#include "fa/core/math.h"
#include "fa/scene/world.h"

namespace fa {

// A world-space axis-aligned box. A 2D piece has min.z == max.z == 0.
struct PieceBounds {
    Vec3 min{0, 0, 0};
    Vec3 max{0, 0, 0};
};

// The box of the piece rooted at `root` (the root and all its descendants). With a LevelPiece on the root whose autoBounds is
// false: its boundsMin / boundsMax corners carried through the root's world matrix (the box around the turned box). Otherwise
// the union of the 2D visuals (entity_world_rect, the definition behind entity.bounds(): x and y only) and of every
// MeshRenderer's mesh box (a primitive, a glTF model or a procedural "mesh:N" mesh, the 8 corners carried through the entity's
// world matrix). A mesh that cannot be read is skipped. nullopt when the piece has no measurable visual and no manual box.
// The renderer's own bounds (skinning, instances) are not used: the scene only knows the mesh geometry.
std::optional<PieceBounds> piece_bounds(const World& world, Entity root);

// One Connector of a piece, placed in the world.
struct PieceConnector {
    Entity entity = kNullEntity;
    Vec3 position{0, 0, 0};  // world position of the entity
    Vec3 facing{
        1, 0, 0};  // world facing, unit length (the local facing carried through the world matrix's rotation and scale)
    std::string type;
    float size = 1.0f;
};

// Every Connector on `root` and its descendants, depth first in child order (the root first), so the order is stable.
std::vector<PieceConnector> collect_connectors(const World& world, Entity root);

}  // namespace fa
