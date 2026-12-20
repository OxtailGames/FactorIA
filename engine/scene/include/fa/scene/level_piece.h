// Measuring a level piece (a room, corridor or junction prefab instance) for level.assemble: the box that overlaps are rejected
// with, and the position and facing of every Connector on it. Each measure comes in two forms: in WORLD space (where the instance
// is now) and in ROOT space (relative to the piece's root, measured once per prefab: a placer tries many candidate poses by
// carrying the root-space result through the candidate's matrix instead of instantiating each candidate).
//
// Both forms skip every INACTIVE descendant (EntityInfo.active false) with its whole subtree, so a disabled variant neither
// grows the box nor adds connectors; the root itself is always measured. A problem (a mesh that cannot be read, a connector that
// cannot match) is added to the optional `problems` list as a teaching sentence (entity id, what is wrong, how to fix it) and
// the offending mesh or connector is left out; the caller reports it.
#pragma once

#include <optional>
#include <string>
#include <utility>
#include <vector>

#include "fa/core/math.h"
#include "fa/scene/components.h"
#include "fa/scene/world.h"

namespace fa {

// An axis-aligned box. `is3D` is true when a mesh contributed (or the manual LevelPiece box has a z extent); a 2D piece has
// min.z == max.z == 0. A piece that mixes 2D visuals and meshes gets its z extent from the meshes only: the 2D visuals add x and y.
struct PieceBounds {
    Vec3 min{0, 0, 0};
    Vec3 max{0, 0, 0};
    bool is3D = false;
};

// The box of the piece rooted at `root` (the root and its active descendants). With a LevelPiece on the root whose autoBounds is
// false: its boundsMin / boundsMax corners (sorted) carried through the root's matrix (the box around the turned box). Otherwise
// the union of the 2D world-space visuals (the footprints behind entity.bounds(): x and y only) and of every MeshRenderer's mesh
// box (a primitive, a glTF model read under world.import_limits(), or a procedural "mesh:N" mesh; the 8 corners carried through
// the entity's matrix). nullopt when nothing is measurable (check `problems` to tell an empty piece from an unreadable mesh).
// The renderer's own bounds (skinning, instances) are not used: the scene only knows the mesh geometry.
// piece_bounds: world space. piece_bounds_local: root space (the root's own transform removed, so the same prefab always gives the
// same box wherever it stands).
std::optional<PieceBounds> piece_bounds(const World& world, Entity root, std::vector<std::string>* problems = nullptr);
std::optional<PieceBounds> piece_bounds_local(const World& world, Entity root,
                                              std::vector<std::string>* problems = nullptr);

// `box` carried through `m`: the box around its 8 transformed corners (conservative for a turn that is not a multiple of 90
// degrees). is3D is kept.
PieceBounds transform_bounds(const PieceBounds& box, const Mat4& m);

// True when the two boxes overlap by MORE than `margin` on every axis they compare (the penetration depth of each axis must exceed
// it). Boxes that only touch face to face do not overlap at margin 0; a negative margin demands a gap of that size. `ignoreZ`
// compares x and y only (2D pieces). Conservative for pieces turned by anything but multiples of 90 degrees: the boxes are
// axis-aligned boxes around the turned shape, so they can report an overlap the shapes do not have.
bool bounds_overlap(const PieceBounds& a, const PieceBounds& b, float margin, bool ignoreZ);
// The same with ignoreZ = neither box is3D.
bool bounds_overlap(const PieceBounds& a, const PieceBounds& b, float margin = 0.0f);

// One Connector of a piece.
struct PieceConnector {
    Entity entity = kNullEntity;
    std::string id;          // EntityInfo.id of the connector's entity, for messages
    Vec3 position{0, 0, 0};  // position of the entity (world or root space, by the function that made it)
    Vec3 facing{1, 0, 0};    // unit length: the local facing carried through the matrix's rotation and scale
    std::string type;
    float size = 1.0f;
};

// Every valid Connector on `root` and its active descendants, depth first in child order (the root first), so the order is stable.
// A connector whose facing is zero (or collapses to zero under the matrix) or whose size is not above 0 (or not finite) is a problem
// and is left out. collect_connectors: world space; collect_connectors_local: root space.
std::vector<PieceConnector> collect_connectors(const World& world, Entity root,
                                               std::vector<std::string>* problems = nullptr);
std::vector<PieceConnector> collect_connectors_local(const World& world, Entity root,
                                                     std::vector<std::string>* problems = nullptr);

// `c` carried through `m` (position as a point, facing as a direction, renormalised).
PieceConnector transform_connector(const PieceConnector& c, const Mat4& m);

// How two connectors are compared by connectors_match.
struct ConnectorMatchOptions {
    float sizeTolerance = 0.01f;    // the sizes may differ by this much (world units)
    float facingTolerance = 0.01f;  // dot(facingA, facingB) must be <= -(1 - facingTolerance): about 8 degrees at 0.01
    // Pairs of types that join although they differ (both orders count). Equal types always join.
    std::vector<std::pair<std::string, std::string>> compatibleTypes;
};

// The ONE definition of "these two connectors join": the types are equal (or listed as compatible), the sizes are equal within
// the tolerance and the facings (both in the same space, normally the world) are opposite.
bool connectors_match(const PieceConnector& a, const PieceConnector& b, const ConnectorMatchOptions& options = {});

// The strings of LevelPiece.tags, in order; entries that are not strings are ignored.
std::vector<std::string> piece_tags(const LevelPiece& piece);

}  // namespace fa
