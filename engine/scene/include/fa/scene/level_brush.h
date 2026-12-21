// The brush kernel of level documents (M113, package 1a): the geometry of every brush kind, the fold of a brush list into one solid
// and the level-space texture coordinates (built by 113.1a; 113.0 declared the API so that the cell builder, 113.1b, was written beside it).
// "Level space" is the document's own frame: the LevelGeometry entity's Transform is applied afterwards, so moving the entity moves
// the texture with the geometry.
//
// The document these work on is level_doc.h (read its header first: the frame of a brush, flip, corners and clips). GPU-free and
// deterministic like model_kernel.h: the same document gives the same bits on every platform (fa::det trigonometry, no random numbers,
// no clock). The boolean is model_boolean (model_kernel.h's Manifold backend), so a brush must make a CLOSED solid.
//
// ---- the faces of each kind: the keys of `faceMaterials` (fixed here; a later package adds none) ----
// A face key is the brush's OWN face, named in its local frame before `flip` and `rotation` (so a rotated or mirrored brush keeps
// its materials on the same faces). Each face is flat unless a corner offset bends it (the kernel then triangulates it along the
// shorter diagonal). The faces, in the order level_face_keys() lists them:
//   box       "+x" "-x" "+y" "-y" "+z" "-z"        the six sides of the bounds.
//   wedge     "slope" "-z" "-y" "+x" "-x"          the high wall is at -z (full height), the slope descends to +z at the bottom:
//                                                  the low edge is (y -, z +). "+x" and "-x" are the triangular sides.
//   cylinder  "+y" "-y" "side0".."side<n-1>"       n = sides; vertex k is at angle 2*pi*k/n from +X towards +Z on the ellipse of
//                                                  semi-axes size.x/2, size.z/2; side i joins vertex i to vertex i+1 (the last wraps).
//   stairs    "-y" "-z" "+x" "-x" "tread0".."tread<n-1>" "riser0".."riser<n-1>"
//                                                  n = steps, climbing towards -Z: step 0 is the lowest, at +Z. Step i occupies depth
//                                                  size.z/n from z = +size.z/2 - i*size.z/n towards -Z; its tread is at height
//                                                  -size.y/2 + (i+1)*size.y/n; riser i is the vertical face at the +Z side of step i
//                                                  (riser0 faces +Z). "-z" is the back wall (the full height); "+x" and "-x" are the
//                                                  stepped sides; "-y" is the underside.
//   arch      "+z" "-z" "+y" "-y" "+x" "-x" "inner"  a wall (the bounds) with a doorway through it along Z, centred in x, from the
//                                                  bottom: width openingWidth, straight sides up to openingHeight - openingWidth/2, a
//                                                  half circle (segments straight pieces) on top. "inner" is the whole doorway surface.
//   polygon   "+y" "-y" "side0".."side<n-1>"       n = points; side i joins point i to point i+1 (the last wraps); the outline runs
//                                                  counter-clockwise seen from above, so the sides' normals point out. +y is at
//                                                  y = +size.y/2, -y at -size.y/2.
//   every kind, one per entry of `clips`: "clip0".."clip<m-1>"   the face the clip plane makes (nothing when the plane misses the brush).
// Wildcards in faceMaterials (level_face_wildcards): "side" (every sideN), "tread", "riser", "clip" (every clipN). Which slot a face
// uses: level_face_material() (exact key, then wildcard, then the brush's `material`).
//
// The mesh of one brush is a CLOSED solid in LEVEL space (the document's frame), triangles counter-clockwise seen from outside, normals flat per face,
// `uvs` zero (level_world_uv writes them after the fold), `triParts` = the slot index of each triangle's face (see LevelSlotOfFace).
#pragma once

#include <cstddef>
#include <cstdint>
#include <functional>
#include <string_view>
#include <vector>

#include "fa/core/types.h"
#include "fa/scene/level_doc.h"
#include "fa/scene/model_kernel.h"

namespace fa {

// Maps a face key ("+x", "tread3") to the material slot index its triangles carry as `triParts`.
using LevelSlotOfFace = std::function<std::uint32_t(std::string_view faceKey)>;

// The slot function of a brush of `doc`: level_face_material() of the key, then level_material_index(); an unknown slot gives the
// slot of "default" (the document is checked first, so that does not happen for a document that passed level_doc_issues).
// (This one is built already: it is a lookup, not geometry.)
LevelSlotOfFace level_slot_function(const LevelDoc& doc, const LevelBrush& brush);

// The closed level-space mesh of one brush: its kind's solid from the bounds, params and corners, cut by the clips, then flipped,
// rotated and moved (level_brush_matrix). An empty mesh is an error ("the clip planes leave nothing of the brush"), not a result.
// Needs the brush to be valid (level_doc_issues).
Result<ModelMesh> brush_mesh(const LevelBrush& brush, const LevelSlotOfFace& slotOfFace);
// Same, for brush `brushIndex` of the document (the slots come from level_slot_function). Errors name "/brushes/<index>".
Result<ModelMesh> brush_mesh(const LevelDoc& doc, std::size_t brushIndex);

// One entry of a fold: the brush's mesh and what it does.
struct LevelFoldItem {
    std::size_t brushIndex = 0;  // the brush's place in the document, for error messages ("/brushes/<n>")
    LevelBrushMode mode = LevelBrushMode::Add;
    ModelMesh mesh;
};
// Folds the items, in order, into one solid: a run of consecutive "add" items is one union, a run of consecutive "subtract" items is
// one difference of everything before the run minus the union of the run. A subtract before anything was added is skipped. The
// result may be empty (a valid level with nothing in it). The result is a CONCATENATION of the connected solids (islands; a sealed
// cavity goes with the outer shell around it), not one welded mesh: two islands share no vertex. Keeps each triangle's `triParts`. Where the island fold's booleans fail (cavities that
// touch along an edge), it retries once with one boolean per brush against everything before and returns that when it succeeds,
// else the island fold's error. Deterministic: the items are combined in
// list order, never by size or thread. Errors: a boolean that fails names the brush ("/brushes/<n>") and why.
Result<ModelMesh> level_fold(const std::vector<LevelFoldItem>& items);

// Writes `uvs` of every vertex of `mesh` from its position, the same way on every cell: a box projection in LEVEL-space metres (the
// document's frame, so a texture continues across brushes, cells and rebuilds; the entity's Transform moves it with the level).
// Per triangle the dominant axis of its normal picks the plane (ties: y, then x, then z); on that plane the metres (a, b) are
//   +Z face: a = x, b = y     -Z face: a = -x, b = y     +X face: a = -z, b = y     -X face: a = z, b = y
//   +Y face: a = x, b = -z    -Y face: a = x, b = z
// (b grows downwards like the image rows and model_uv.h's box projection). With the slot's metresPerTile m, scale (sx, sy), rotation
// r (degrees) and offset (ox, oy) the exact formula is
//   k = (m * sx, m * sy)                         metres per repeat along u and v
//   u = (c * a - s * b) / k.x + ox / k.x         c = cos(r), s = sin(r), the plain 2D rotation matrix
//   v = (s * a + c * b) / k.y + oy / k.y         of the pair (a, b) as written (b is down on the image); offset is in metres
// i.e. uv = R(r) * (p / k) + offset / k with the rotation applied to the metres first. Example: slot m = 2, scale (1, 1), r = 0,
// offset (1, 0): the point x = 3, y = 0, z = 0 of a +Z face has uv (2, 0). With r = 90 the point (a, b) = (2, 0) goes to (u, v) = (0, 1).
// `slots` are the material slots (doc.materials): the slot of a triangle is its `triParts` entry. A mesh whose triangles share a vertex
// across two planes gets the vertex duplicated (flat faces: the builder keeps one vertex per face corner already). Error when a
// `triParts` entry is not a slot.
Result<void> level_world_uv(ModelMesh& mesh, const std::vector<LevelMaterial>& slots);

}  // namespace fa
