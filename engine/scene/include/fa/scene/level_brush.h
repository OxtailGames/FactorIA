// The brush kernel of level documents (M113, package 1a): the geometry of every brush kind, the fold of a brush list into one solid
// and the world-space texture coordinates. DECLARED by 113.0 so that the cell builder (113.1b) and the tools can be written against
// it while 1a writes the bodies: in this version brush_mesh, level_fold and level_world_uv return the error "not built yet (M113.1a)".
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
// The mesh of one brush is a CLOSED solid in WORLD space, triangles counter-clockwise seen from outside, normals flat per face,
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

// The closed world-space mesh of one brush: its kind's solid from the bounds, params and corners, cut by the clips, then flipped,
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
// result may be empty (a valid level with nothing in it). Keeps each triangle's `triParts`. Deterministic: the items are combined in
// list order, never by size or thread. Errors: a boolean that fails names the brush ("/brushes/<n>") and why.
Result<ModelMesh> level_fold(const std::vector<LevelFoldItem>& items);

// Writes `uvs` of every vertex of `mesh` from its position, the same way on every cell: a box projection in WORLD metres (so a
// texture continues across brushes, cells and rebuilds). Per triangle the dominant axis of its normal picks the plane (ties: y, then
// x, then z); on that plane u and v are
//   +Z face: u = x, v = y     -Z face: u = -x, v = y     +X face: u = -z, v = y     -X face: u = z, v = y
//   +Y face: u = x, v = -z    -Y face: u = x, v = z
// (v grows downwards like the image rows and model_uv.h's box projection), divided by the slot's metresPerTile * scale, rotated by
// turned by `rotation` degrees around the origin of the plane (u, v) and moved by `offset` metres.
// `slots` are the material slots (doc.materials): the slot of a triangle is its `triParts` entry. A mesh whose triangles share a vertex
// across two planes gets the vertex duplicated (flat faces: the builder keeps one vertex per face corner already). Error when a
// `triParts` entry is not a slot.
Result<void> level_world_uv(ModelMesh& mesh, const std::vector<LevelMaterial>& slots);

}  // namespace fa
