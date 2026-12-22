// The cells of a level (M113.1b): which brushes of a level document touch which column, the mesh of one column, and which columns an
// edit makes stale. Pure data in, pure data out (no World, no MeshStore, no file, no clock): engine/runtime/src/level_geometry_system.cpp
// is what keeps the entities, the meshes and the colliders of the columns; tools (level.bake, level.check) read the same cells.
//
// ---- a column ----
// The level is cut in columns of `cellSize` x `cellSize` metres on the XZ plane, full height (level_doc.h, "the cells"). Column (x, z)
// is [x * cellSize, (x + 1) * cellSize] along X and the same along Z. A column is built from every brush that overlaps it:
//   1. the brushes' solids are folded in document order (level_brush.h: level_fold), so an add and a subtract inside the column act
//      exactly as they do in the whole level (a brush acts on every point on its own, so the part of the fold inside a column does not
//      depend on the brushes outside it);
//   2. the fold is cut to the column, widened by kLevelCellOverlap on each side. The cut makes faces on the four planes of the widened
//      box (the "caps"); they are not part of the level and are dropped. A face of the level that lies exactly on a column's own border
//      (a wall that ends where the column ends) is kept, because the caps are NOT on the border but kLevelCellOverlap outside it;
//   3. the triangles are split by material slot (one submesh per slot, in the order of the document's `materials`), and every vertex gets
//      its world-space texture coordinates (level_world_uv), so a texture runs on across columns and rebuilds.
// So two neighbouring columns overlap by 2 * kLevelCellOverlap (2.7 cm) and their meshes are open along the cut; the picture has no gap
// and no inner face where two boxes meet at a border, and the collider (the same mesh) has no gap either. The overlap draws the strip
// twice, the same colour on the same plane: a slot that is alpha-blended shows it a little darker there.
//
// The occluder of a column (for `LevelGeometry.occluders`) is the part of its triangles that lies in large flat faces: the connected
// triangles with the same normal whose area is at least `occluderMinArea` square metres, taken from the slots that are opaque. A
// small face (a step, a trim, a cylinder's facet) hides little and costs raster time.
//
// ---- which columns an edit makes stale ----
// level_dirty_cells(old, new) lists the columns whose mesh may differ between two documents: those the changed, added or removed
// brushes overlap (before and after), or every column when the cell size, the material slots or the order of the brushes changed.
// A brush's name, tags, group and `locked` are not geometry: changing only those makes no column stale.
#pragma once

#include <cstddef>
#include <cstdint>
#include <vector>

#include "fa/core/types.h"
#include "fa/scene/level_doc.h"
#include "fa/scene/mesh_store.h"

namespace fa {

// Half of the overlap of two neighbouring columns, metres. Not a multiple of any grid step an editor uses (0.25, 0.1, 0.01...), so no
// face of a level lies exactly on the plane the cut makes (the caps are told from the level's own faces by being a part of their own).
inline constexpr float kLevelCellOverlap = 0.0137f;
// The faces of the occluder: at least this many square metres (level_build_cell's default).
inline constexpr float kLevelOccluderMinArea = 1.0f;
// The most (brush, column) pairs level_cells_of keeps: it is the memory of the lists, and a document that reaches it (thousands of
// brushes each as wide as the whole level) is refused with the brush to blame.
inline constexpr std::size_t kLevelMaxCellBrushRefs = std::size_t(1) << 20;

// A column's place on the grid.
struct LevelCellCoord {
    std::int32_t x = 0, z = 0;
    friend bool operator==(const LevelCellCoord&, const LevelCellCoord&) = default;
    // Row by row: z first, then x. The order every list of cells here is in.
    friend bool operator<(const LevelCellCoord& a, const LevelCellCoord& b) {
        return a.z != b.z ? a.z < b.z : a.x < b.x;
    }
};

// One column and the brushes (indices into doc.brushes, in document order) that overlap it.
struct LevelCell {
    LevelCellCoord coord;
    std::vector<std::uint32_t> brushes;
};

// The columns of the level that have something to build: those some ADDITIVE brush belongs to (level_brush_cell_range), each with every
// brush that overlaps the column widened by kLevelCellOverlap, subtractive ones included. Sorted row by row. Empty for a level with no
// additive brush. Errors (a document level_doc_issues would refuse, built by hand): more than kLevelMaxCells columns, or more than
// kLevelMaxCellBrushRefs (brush, column) pairs; the message names the brush ("/brushes/<n>") and says how to fix it.
Result<std::vector<LevelCell>> level_cells_of(const LevelDoc& doc);

// What one column builds. `render` is ready for MeshStore::create/update (positions, normals, uvs, indices and one submesh per slot that
// has triangles; its material is the slot's name, colour, texture, roughness and metalness; the part is the slot's name). `occluder` has
// positions and indices only. Both are empty when the column holds nothing (every brush of it is cut away).
struct LevelCellMesh {
    LevelCellCoord coord;
    MeshInput render;
    MeshInput occluder;
    std::size_t vertices = 0, triangles = 0;  // of `render`
    std::size_t occluderTriangles = 0;
    bool empty() const { return render.indices.empty(); }
};

// Builds one column (the steps in the header comment). `cell` comes from level_cells_of(doc) of the SAME document. Errors say which
// column and which brush: a brush that cannot be built, a boolean that fails, a column with more triangles than a boolean takes
// (kModelMaxBooleanTriangles). Deterministic: the same document gives the same mesh on every run (the floats of two machines may
// differ in the last bit).
Result<LevelCellMesh> level_build_cell(const LevelDoc& doc, const LevelCell& cell,
                                       float occluderMinArea = kLevelOccluderMinArea);

// The columns whose mesh may differ between `oldDoc` and `newDoc` (the header comment says which), sorted row by row, each once. Pure:
// it never builds a mesh. The coordinates are those of `newDoc`'s grid; a caller that keeps columns of the old grid drops the ones
// `newDoc` has no cell for (level_cells_of) itself. A cell size change lists every column of the new document's rectangle.
std::vector<LevelCellCoord> level_dirty_cells(const LevelDoc& oldDoc, const LevelDoc& newDoc);

// Does the brush affect what is built? (Not its name, tags, group or `locked`.) What level_dirty_cells compares.
bool level_brush_same_geometry(const LevelBrush& a, const LevelBrush& b);

// The columns (of the document's grid) that overlap the brush's bounds widened by kLevelCellOverlap: the ones whose mesh the brush can
// change. `empty` never; at most kLevelMaxCells for a brush of a valid document.
LevelCellRange level_brush_build_range(const LevelBrush& brush, float cellSize);

}  // namespace fa
