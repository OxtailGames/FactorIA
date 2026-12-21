// The voxel edit kernel (M107): every change a tool, a command or a script makes to a VoxelGrid (voxel_grid.h). Pure code:
// integer maths, a fixed walk order (the ORDER of voxel_grid.h: y outer, then z, then x), and a result that depends on nothing
// but the arguments.
//
// CHANGES. A writing function returns the list of cells that changed: each cell once, in the order the cells were first
// written, with `before` (the value at the start of the call) and `after` (the value at the end). A cell that ends with the value
// it started with is not listed. voxel_apply_changes() puts the list back (undo) or again (redo), exactly; a command builds its
// undo from it and a volume marks the chunks of the cells dirty. Value 0 = empty = remove the cell.
//
// CLIPPING AND CAPS. A cell that lies outside the grid is skipped silently (an edit may hang over the border). A region, a list or
// a sphere whose box holds more than kVoxelMaxCells cells is refused with an error before anything is allocated or written;
// the size is that of the region as asked for, not as clipped. A grid whose `cells` do not match its size is refused too. Every
// error says what is wrong and how to fix it.
#pragma once

#include <cstddef>
#include <cstdint>
#include <span>
#include <vector>

#include "fa/core/image.h"
#include "fa/core/math.h"
#include "fa/core/types.h"
#include "fa/scene/voxel_grid.h"

namespace fa {

// A cell and the value to write there.
struct VoxelCell {
    VoxelCoord at;
    std::uint8_t value = 0;
};

enum class VoxelFace { PosX, NegX, PosY, NegY, PosZ, NegZ };
enum class VoxelAxis { X, Y, Z };
// Which half of the grid is copied onto the other: LowToHigh copies the cells with the smaller coordinate on the axis onto the
// mirrored cells with the larger one (the middle plane of an odd side stays), HighToLow the other way, Flip swaps the two halves
// (the whole grid is turned over along the axis).
enum class VoxelMirrorMode { LowToHigh, HighToLow, Flip };
enum class VoxelBoolean { Union, Subtract, Intersect };

// The outward normal of a face as a cell step, e.g. PosY = (0, 1, 0).
VoxelCoord voxel_face_normal(VoxelFace face);

// Puts a list of changes back (`undo`: every cell gets its `before`) or again (every cell gets its `after`). Cells outside the grid
// are skipped. Returns how many cells were written.
std::size_t voxel_apply_changes(VoxelGrid& grid, std::span<const VoxelChange> changes, bool undo);

// Writes a list of cells in order (a cell listed twice ends with the last value). A list over kVoxelMaxCells is an error.
Result<std::vector<VoxelChange>> voxel_set(VoxelGrid& grid, std::span<const VoxelCell> cells);

// Fills the box between two corner cells, both inclusive, given in any order. The box (as asked for) holds at most kVoxelMaxCells.
Result<std::vector<VoxelChange>> voxel_box(VoxelGrid& grid, VoxelCoord a, VoxelCoord b, std::uint8_t value);

// Fills the cells within `radius` cells of the centre cell: (dx, dy, dz) are the offsets from the centre and a cell is in when
// dx*dx + dy*dy + dz*dz <= radius*radius (radius 0 = the centre cell, radius 1 = the centre and its 6 neighbours, radius 2 adds the
// cells at (2,0,0) and (1,1,1) but not (2,1,0)...). Symmetric on every axis. radius >= 0; the box (2 radius + 1)^3 is at most kVoxelMaxCells.
Result<std::vector<VoxelChange>> voxel_sphere(VoxelGrid& grid, VoxelCoord centre, int radius, std::uint8_t value);

// Flood fill: the cells 6-connected to `from` that hold the same value as `from` (empty included, bounded by the grid) get `value`.
// An error when `from` is outside the grid. Nothing changes when `value` is already the value of `from`. Peak memory on a large region: one flag byte per cell plus a 12-byte queue entry per region cell (13 bytes per cell: about 218 MB, 208 MiB, at
// kVoxelMaxCells, besides the grid and the returned changes at sizeof(VoxelChange) each). Written in breadth-first
// order, neighbours -x +x -y +y -z +z.
Result<std::vector<VoxelChange>> voxel_fill(VoxelGrid& grid, VoxelCoord from, std::uint8_t value);

// The face tool of MagicaVoxel. `cell` must be filled and its face towards `face` exposed (the neighbour there is empty or outside the
// grid). The region is every cell 4-connected to it in the plane of that face that is filled, has the same exposed face and, when
// `sameColorOnly`, the same value (otherwise any colour). layers > 0 adds copies of the region cells (each with its own value) on the
// `layers` cells beyond it, overwriting what is in the way; layers < 0 removes the region and the |layers| - 1 layers behind it
// (inwards); layers == 0 changes nothing. Cells outside the grid are clipped. Written layer by layer, nearest first.
Result<std::vector<VoxelChange>> voxel_extrude(VoxelGrid& grid, VoxelCoord cell, VoxelFace face, int layers,
                                               bool sameColorOnly);

// Mirrors the grid along `axis` (see VoxelMirrorMode).
Result<std::vector<VoxelChange>> voxel_mirror(VoxelGrid& grid, VoxelAxis axis, VoxelMirrorMode mode);

// Paint: recolours the FILLED cells (never adds one) to `color` (1..255). `onlyIndex` 0 = every filled cell, 1..255 = only the
// cells that hold that index.
Result<std::vector<VoxelChange>> voxel_paint_box(VoxelGrid& grid, VoxelCoord a, VoxelCoord b, std::uint8_t color,
                                                 std::uint8_t onlyIndex = 0);
Result<std::vector<VoxelChange>> voxel_paint_sphere(VoxelGrid& grid, VoxelCoord centre, int radius, std::uint8_t color,
                                                    std::uint8_t onlyIndex = 0);
Result<std::vector<VoxelChange>> voxel_paint_cells(VoxelGrid& grid, std::span<const VoxelCoord> cells,
                                                   std::uint8_t color, std::uint8_t onlyIndex = 0);

// Puts grid `b` into `a`, its cell (0,0,0) at `offset` in `a`. Union: where b is filled, a gets b's colour. Subtract: where b is filled,
// a is emptied. Intersect: a keeps its cell only where b is filled (every other cell of a, also outside b's box, is emptied). `b` must not be `a` itself (an error).
Result<std::vector<VoxelChange>> voxel_boolean(VoxelGrid& a, const VoxelGrid& b, VoxelCoord offset, VoxelBoolean mode);

// Raises columns from a picture. Pixel (px, py) is the column x = px, z = py: image x -> +X and image row 0 (the TOP row) -> z = 0, the
// -Z end, so the bottom of the picture is the end towards the viewer (+Z). Its luminance (Rec. 709 weights in integers, alpha
// ignored) gives the height h = round(luminance / 255 * maxHeight) cells (0..maxHeight, at most the grid's height): the column is
// filled for y < h and emptied above, so the covered columns are replaced. Colour: `colorIndex` 1..255 for every cell, or 0 = the
// palette entry nearest to the pixel (voxel_palette_nearest; `palette` is then required and needs a colour with alpha above 0). The part of the picture outside the grid
// is clipped. maxHeight is 1..kVoxelMaxSide.
Result<std::vector<VoxelChange>> voxel_from_heightmap(VoxelGrid& grid, const Image& image, int maxHeight,
                                                      std::uint8_t colorIndex, const VoxelPalette* palette);

// Every cell holding index `from` (1..255) gets `to` (0..255; 0 removes them).
Result<std::vector<VoxelChange>> voxel_replace_color(VoxelGrid& grid, std::uint8_t from, std::uint8_t to);

// The palette index (1..255) whose colour is nearest to `color` by squared distance of r, g and b (alpha of `color` ignored). An entry
// whose alpha is 0 is unused and never chosen. A tie goes to the lowest index. Returns 0 only when every entry is unused.
std::uint8_t voxel_palette_nearest(const VoxelPalette& palette, VoxelColor color);

// What voxel_raycast found.
struct VoxelRayHit {
    bool hit = false;
    VoxelCoord cell;  // the filled cell that was hit
    VoxelCoord
        normal;  // the step of the face the ray entered it by (e.g. (0,1,0) = through its top); (0,0,0) when the ray started inside it
    VoxelCoord
        before;  // the cell the ray was in before: cell + normal. For "add a voxel on this face"; may lie outside the grid
    float distance = 0;  // from the origin to the face, in the length of `dir` once normalised (grid units)
};

// A ray in grid units (cell (x,y,z) is the box [x,x+1] x [y,y+1] x [z,z+1]): Amanatides-Woo walk, starting where the ray enters the
// grid's box when the origin is outside it. `dir` need not be normalised (a zero or non-finite one, or maxDistance <= 0, is a miss).
// The first FILLED cell within maxDistance wins; when the ray crosses two cell boundaries at the same distance (an edge), the
// lower axis (x, then y, then z) is crossed first. An origin inside a filled cell hits it at distance 0.
VoxelRayHit voxel_raycast(const VoxelGrid& grid, Vec3 origin, Vec3 dir, float maxDistance);
// The same walk over cells held elsewhere (a volume's own array), `size.x * size.y * size.z` palette indices in the ORDER of
// voxel_grid.h. A null pointer or a size voxel_grid_size_ok refuses is a miss.
VoxelRayHit voxel_raycast_cells(const std::uint8_t* cells, VoxelCoord size, Vec3 origin, Vec3 dir, float maxDistance);

}  // namespace fa
